#!/bin/sh
# Dijalankan DI DALAM kontainer Alpine armhf (lihat .github/workflows/repo.yml).
# Membangun setiap main/<paket>/APKBUILD yang belum ada .apk-nya di $OUT
# (setelah mengambil paket yang versinya sama dari situs yang sudah terbit),
# menghapus APK usang, lalu membuat dan menandatangani APKINDEX.tar.gz.
#
# Variabel: SRC (checkout repo), OUT (folder hasil, berisi main/<arch>/),
#           KEYNAME (mis. sutriadi-apkrepo.rsa), APK_PRIVKEY (isi kunci privat PEM),
#           SEED_URL (folder armhf situs terbit; kosong = jangan ambil dari situs).
set -eu
: "${SRC:=/src}" "${OUT:=/out}" "${KEYNAME:=sutriadi-apkrepo.rsa}"
[ -n "${APK_PRIVKEY:-}" ] || { echo "Secret APK_PRIVKEY kosong/belum diset (lihat README bagian Kunci)" >&2; exit 1; }

MIRROR="${MIRROR:-https://dl-cdn.alpinelinux.org/alpine}"
VER=$(cut -d. -f1,2 /etc/alpine-release)
printf '%s/v%s/main\n%s/v%s/community\n' "$MIRROR" "$VER" "$MIRROR" "$VER" > /etc/apk/repositories
apk add --no-cache abuild alpine-sdk curl >/dev/null
ARCH=$(apk --print-arch)
adduser -D builder 2>/dev/null || true
addgroup builder abuild

KEYDIR=/home/builder/.abuild
install -d -o builder -m 700 "$KEYDIR"
( umask 077; printf '%s\n' "$APK_PRIVKEY" > "$KEYDIR/$KEYNAME" )
chown builder "$KEYDIR/$KEYNAME"
openssl rsa -in "$KEYDIR/$KEYNAME" -pubout -out "$KEYDIR/$KEYNAME.pub" 2>/dev/null
cp "$KEYDIR/$KEYNAME.pub" /etc/apk/keys/
# Kunci publik di repo harus sama dengan kunci privat dari Secret.
if [ ! -f "$SRC/keys/$KEYNAME.pub" ]; then
	echo "keys/$KEYNAME.pub belum ada di repo (lihat README bagian Kunci)" >&2
	exit 1
fi
if ! cmp -s "$KEYDIR/$KEYNAME.pub" "$SRC/keys/$KEYNAME.pub"; then
	echo "Kunci privat (Secret APK_PRIVKEY) tidak cocok dengan keys/$KEYNAME.pub" >&2
	exit 1
fi
printf 'PACKAGER_PRIVKEY="%s"\nREPODEST="%s"\nJOBS=%s\n' \
	"$KEYDIR/$KEYNAME" "$OUT" "$(nproc)" > "$KEYDIR/abuild.conf"
chown builder "$KEYDIR/abuild.conf"

DEST="$OUT/main/$ARCH"
mkdir -p "$DEST"
chown -R builder "$OUT"

# Paket yang diinginkan menurut APKBUILD saat ini (nama-versi-rilis.apk).
want=""
for d in "$SRC"/main/*/; do
	[ -f "$d/APKBUILD" ] || continue
	want="$want $(cd "$d" && sh -c '. ./APKBUILD; echo "$pkgname-$pkgver-r$pkgrel.apk"')"
done

# Pakai ulang paket yang sudah terbit di situs: unduh setiap paket yang diinginkan
# dan belum ada di $OUT, bila versi yang sama tercantum di APKINDEX situs.
# Indeks dan paket diperiksa tanda tangannya dengan kunci repo sebelum dipakai;
# yang gagal diperiksa dibangun ulang. SEED_URL kosong = matikan.
SEED_URL="${SEED_URL-https://apkrepo.sutriadi.com/v$VER/main/$ARCH}"
if [ -n "$SEED_URL" ]; then
	seed=$(mktemp -d)
	if curl -fsSL --retry 3 -o "$seed/APKINDEX.tar.gz" "$SEED_URL/APKINDEX.tar.gz" &&
		apk verify "$seed/APKINDEX.tar.gz" >/dev/null 2>&1; then
		tar xzf "$seed/APKINDEX.tar.gz" -O APKINDEX |
			awk -F: '/^P:/{p=$2} /^V:/{print p "-" $2 ".apk"}' > "$seed/published"
		for f in $want; do
			[ -f "$DEST/$f" ] && continue
			grep -qxF "$f" "$seed/published" || continue
			if curl -fsSL --retry 3 -o "$seed/$f" "$SEED_URL/$f" &&
				apk verify "$seed/$f" >/dev/null 2>&1; then
				mv "$seed/$f" "$DEST/$f"
				echo ">> $f diambil dari situs"
			else
				echo ">> $f di situs gagal diunduh/diperiksa, akan dibangun"
			fi
		done
	else
		echo ">> APKINDEX situs tidak bisa dibaca atau tanda tangan tidak cocok; semua paket yang belum ada dibangun"
	fi
	rm -rf "$seed"
	chown -R builder "$OUT"
fi

# Indeks semua paket yang sudah ada lalu tandatangani. abuild memasang dependensi dari sini,
# jadi paket hasil unduhan atau cache harus sudah terindeks sebelum paket lain dibangun.
index() {
	(
		cd "$DEST"
		ls *.apk >/dev/null 2>&1 || exit 0
		rm -f APKINDEX.tar.gz
		apk index --no-warnings --allow-untrusted -o APKINDEX.tar.gz --rewrite-arch "$ARCH" \
			--description "apkrepo.sutriadi.com $(date -u +%Y%m%d)" *.apk
		chown builder . APKINDEX.tar.gz
		su builder -c "abuild-sign -k '$KEYDIR/$KEYNAME' '$DEST/APKINDEX.tar.gz'"
	)
}

# RPV dan Tesseract harus dibangun lebih dahulu karena RFM dan RScan bergantung padanya.
# Keduanya muncul lagi di daftar kedua, tetapi dilewati karena .apk-nya sudah ada.
for d in "$SRC"/main/rpv/ "$SRC"/main/tesseract-ocr/ "$SRC"/main/*/; do
	[ -f "$d/APKBUILD" ] || continue
	eval "$(cd "$d" && sh -c '. ./APKBUILD; echo "n=$pkgname v=$pkgver r=$pkgrel"')"
	f="$n-$v-r$r.apk"
	if [ -f "$DEST/$f" ]; then
		echo ">> $f sudah ada (situs/cache), lewati"
		continue
	fi
	echo ">> membangun $f"
	# abuild menaruh hasil di $REPODEST/<nama folder induk>/<arch>, jadi folder induk = "main".
	w=/home/builder/main/$n
	rm -rf "$w"; mkdir -p "$w"; cp -r "$d"/. "$w"/; chown -R builder /home/builder/main
	# Jika recipe menandai checksum SKIP/kosong, hitung checksum arsip sumber
	# yang dipatok ke commit sebelum build. Ini juga memperbarui APKBUILD sementara.
	if grep -q 'SKIP' "$w/APKBUILD" || grep -q '^sha512sums=""$' "$w/APKBUILD"; then
		echo ">> menghitung checksum sumber $n"
		su builder -c "cd '$w' && abuild checksum"
	fi
	index
	su builder -c "cd '$w' && abuild -r"
done

# Buang paket yang tidak lagi ada APKBUILD-nya (versi lama).
for f in "$DEST"/*.apk; do
	[ -e "$f" ] || continue
	case " $want " in *" $(basename "$f") "*) ;; *) echo ">> hapus usang $(basename "$f")"; rm -f "$f";; esac
done

# Indeks ulang semua paket, tanpa versi lama yang baru saja dihapus.
index
chown -R "${OUT_UID:-0}" "$OUT"
ls -la "$DEST"
