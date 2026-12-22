#!/bin/sh
# Dijalankan DI DALAM kontainer Alpine armhf (lihat .github/workflows/repo.yml).
# Membangun setiap main/<paket>/APKBUILD yang belum ada .apk-nya di $OUT,
# menghapus APK usang, lalu membuat dan menandatangani APKINDEX.tar.gz.
#
# Variabel: SRC (checkout repo), OUT (folder hasil, berisi main/<arch>/),
#           KEYNAME (mis. sutriadi-apkrepo.rsa), APK_PRIVKEY (isi kunci privat PEM).
set -eu
: "${SRC:=/src}" "${OUT:=/out}" "${KEYNAME:=sutriadi-apkrepo.rsa}"
[ -n "${APK_PRIVKEY:-}" ] || { echo "Secret APK_PRIVKEY kosong/belum diset (lihat README bagian Kunci)" >&2; exit 1; }

MIRROR="${MIRROR:-https://dl-cdn.alpinelinux.org/alpine}"
VER=$(cut -d. -f1,2 /etc/alpine-release)
printf '%s/v%s/main\n%s/v%s/community\n' "$MIRROR" "$VER" "$MIRROR" "$VER" > /etc/apk/repositories
apk add --no-cache abuild alpine-sdk >/dev/null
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

want=""
# RPV harus dibangun lebih dahulu karena RFM bergantung padanya.
for d in "$SRC"/main/rpv/ "$SRC"/main/*/; do
	[ -f "$d/APKBUILD" ] || continue
	if [ "$d" = "$SRC/main/rpv/" ] && [ "${RPV_DONE:-}" = 1 ]; then continue; fi
	eval "$(cd "$d" && sh -c '. ./APKBUILD; echo "n=$pkgname v=$pkgver r=$pkgrel"')"
	f="$n-$v-r$r.apk"
	want="$want $f"
	if [ -f "$DEST/$f" ]; then
		echo ">> $f sudah ada (cache), lewati"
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
	su builder -c "cd '$w' && abuild -r"
	[ "$n" = rpv ] && RPV_DONE=1
done

# Buang paket yang tidak lagi ada APKBUILD-nya (versi lama).
for f in "$DEST"/*.apk; do
	[ -e "$f" ] || continue
	case " $want " in *" $(basename "$f") "*) ;; *) echo ">> hapus usang $(basename "$f")"; rm -f "$f";; esac
done

# Indeks ulang semua paket (termasuk dari cache) lalu tandatangani.
cd "$DEST"
rm -f APKINDEX.tar.gz
apk index --no-warnings --allow-untrusted -o APKINDEX.tar.gz --rewrite-arch "$ARCH" \
	--description "apkrepo.sutriadi.com $(date -u +%Y%m%d)" *.apk
su builder -c "abuild-sign -k '$KEYDIR/$KEYNAME' '$DEST/APKINDEX.tar.gz'"
chown -R "${OUT_UID:-0}" "$OUT"
ls -la "$DEST"
