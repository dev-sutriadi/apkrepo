# apkrepo, branch `repo`

Sumber repositori paket Alpine **https://apkrepo.sutriadi.com** (Alpine 3.25, `armhf`, Raspberry Pi 1).
Cara memakai repo di Pi ada di [README branch `main`](../../blob/main/README.md).

## Isi

| Jalur | Fungsi |
|---|---|
| `main/<paket>/APKBUILD` | Resep paket (format Alpine abuild). Nama folder induk `main` = nama repo di URL. |
| `keys/sutriadi-apkrepo.rsa.pub` | Kunci publik penanda tangan; disalin ke `/etc/apk/keys/` di Pi. |
| `scripts/build-in-alpine.sh` | Dijalankan di kontainer Alpine armhf: bangun paket, buat dan tandatangani `APKINDEX.tar.gz`. |
| `scripts/make-site.sh` | Susun situs statis (`v3.25/main/armhf/`, kunci publik, `index.html`). |
| `.github/workflows/repo.yml` | Actions: QEMU armhf, build, cek ARMv6, deploy ke GitHub Pages (artefak Pages disimpan 1 hari). |

Setiap push ke branch `repo` menjalankan workflow. Paket yang `pkgver-pkgrel`-nya sama dengan yang sudah terbit
diunduh dari situs (indeks dan paket diperiksa tanda tangannya), lalu dari cache Actions; hanya paket yang berubah
yang dibangun ulang (±4 menit per paket Rust di QEMU). Karena itu, ubah `pkgver` atau naikkan `pkgrel` setiap kali
isi paket berubah.

Hanya satu run berjalan sekaligus. Run yang sedang berjalan tidak dibatalkan; bila beberapa push datang berdekatan,
GitHub mengganti run yang masih antre dengan run terbaru, yang sudah memuat semua commit sebelumnya.

## Menambah atau memperbarui paket

1. Buat `main/<nama>/APKBUILD` (contoh: `main/rfm/APKBUILD`). Sumber diambil dari arsip GitHub per commit.
2. Untuk versi baru: ganti `_commit` dan `pkgver` (mis. `0.1.0_git20261221`), atau naikkan `pkgrel` bila
   hanya resep yang berubah. Perbarui checksum:
   `docker run --rm -v "$PWD":/src alpine:3.25 sh -c 'apk add -q abuild && cd /src/main/<nama> && abuild -F checksum'`
3. Push ke `repo`.

## Kunci

Kunci privat **tidak pernah** di-commit. Ia disimpan di GitHub Secret `APK_PRIVKEY` (isi berkas PEM).
Workflow menolak build bila kunci privat tidak cocok dengan `keys/sutriadi-apkrepo.rsa.pub`.
Membuat pasangan kunci (sekali, di komputer sendiri):

```sh
openssl genrsa -out sutriadi-apkrepo.rsa 4096
openssl rsa -in sutriadi-apkrepo.rsa -pubout -out sutriadi-apkrepo.rsa.pub
gh secret set APK_PRIVKEY -R dev-sutriadi/apkrepo < sutriadi-apkrepo.rsa
```

Lalu commit `sutriadi-apkrepo.rsa.pub` ke `keys/`. Simpan `sutriadi-apkrepo.rsa` di tempat aman (atau hapus;
bila hilang, buat pasangan baru dan pasang ulang kunci publiknya di setiap Pi).

## Uji lokal

```sh
docker run --privileged --rm tonistiigi/binfmt --install arm
mkdir -p out && docker run --rm --platform linux/arm/v6 -v "$PWD":/src:ro -v "$PWD/out":/out \
  -e APK_PRIVKEY="$(cat sutriadi-apkrepo.rsa)" alpine:3.25 sh /src/scripts/build-in-alpine.sh
sh scripts/make-site.sh out site 3.25
```
