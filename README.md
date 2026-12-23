# apkrepo

Repositori paket **Alpine Linux** untuk Raspberry Pi seri awal (Pi 1 / Pi Zero, ARMv6, arsitektur `armhf`),
berisi aplikasi ringan yang kita bangun sendiri. Dilayani sebagai situs statis lewat GitHub Pages di
**https://apkrepo.sutriadi.com**. Dipakai oleh image [raspi-lite](https://github.com/sutriadi/raspi-lite)
(Alpine 3.25).

| Paket | Isi | Sumber |
|---|---|---|
| `rfm` | Pengelola berkas ringan (X11, render CPU) | [oldraspi-fileman](https://github.com/dev-sutriadi/oldraspi-fileman) |
| `rpad` | Editor teks ringan (X11, render CPU) | [oldraspi-text-editor](https://github.com/dev-sutriadi/oldraspi-text-editor) |
| `rsol` | Solitaire Klondike & FreeCell (X11, render CPU) | [oldraspi-solitaire](https://github.com/dev-sutriadi/oldraspi-solitaire) |
| `rmberry` | Game platformer retro (X11, ARMv6) | [oldraspi-marberry](https://github.com/dev-sutriadi/oldraspi-marberry) |

## Memakai repo ini di Raspberry Pi

Jalankan di Pi (Alpine 3.25 armhf):

```sh
# 1. Pasang kunci publik penanda tangan repo
sudo wget -O /etc/apk/keys/sutriadi-apkrepo.rsa.pub https://apkrepo.sutriadi.com/sutriadi-apkrepo.rsa.pub

# 2. Tambahkan repo
echo https://apkrepo.sutriadi.com/v3.25/main | sudo tee -a /etc/apk/repositories

# 3. Perbarui indeks dan pasang aplikasi
sudo apk update
sudo apk add rfm rpad rsol rmberry
```

Ganti `v3.25` dengan versi Alpine di Pi Anda (`cat /etc/alpine-release`) bila repo sudah menyediakan versi itu.
Kunci yang sama juga ada di branch `repo`, berkas [`keys/sutriadi-apkrepo.rsa.pub`](../../blob/repo/keys/sutriadi-apkrepo.rsa.pub).
`apk` menolak indeks atau paket yang tidak ditandatangani kunci ini.

## Struktur branch

- **`main`**: README penggunaan repo.
- **`repo`**: resep paket (`main/<paket>/APKBUILD`), kunci publik, skrip build, dan workflow GitHub Actions
  yang membangun paket di Alpine armhf (QEMU), menandatangani `APKINDEX.tar.gz`, lalu menerbitkannya ke GitHub Pages. Kunci privat hanya disimpan sebagai GitHub Secret `APK_PRIVKEY`, tidak pernah di repo.

Tata letak situs: `https://apkrepo.sutriadi.com/v<versi-alpine>/main/armhf/{APKINDEX.tar.gz,*.apk}`.

## Project responsibilities

See [PROJECT-RESPONSIBILITIES.md](PROJECT-RESPONSIBILITIES.md) for this repository's ownership, work boundaries, release requirements, and hand-off rules within the Raspi + Alpine + Rust App ecosystem.
