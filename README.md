# apkrepo

Repositori paket **Alpine Linux** untuk Raspberry Pi seri awal (Pi 1 / Pi Zero, ARMv6, arsitektur `armhf`),
berisi aplikasi ringan yang kita bangun sendiri. Dilayani sebagai situs statis lewat GitHub Pages di
**https://apkrepo.sutriadi.com**. Dipakai oleh image [raspi-lite](https://github.com/sutriadi/raspi-lite)
(Alpine 3.25).

| Paket | Isi | Sumber |
|---|---|---|
| `rdesk` | Ruztpi Desktop: taskbar dan window manager | [oldraspi-desktop](https://github.com/dev-sutriadi/oldraspi-desktop) |
| `rfm` | Ruztpi File Manager | [oldraspi-fileman](https://github.com/dev-sutriadi/oldraspi-fileman) |
| `rcalc` | Ruztpi Calculator | [oldraspi-kalkulator](https://github.com/dev-sutriadi/oldraspi-kalkulator) |
| `rcontrol` | Ruztpi Control Panel | [oldraspi-cpanel](https://github.com/dev-sutriadi/oldraspi-cpanel) |
| `rterm` | Ruztpi Terminal | [oldraspi-terminal](https://github.com/dev-sutriadi/oldraspi-terminal) |
| `rpad` | Ruztpi Text Editor | [oldraspi-text-editor](https://github.com/dev-sutriadi/oldraspi-text-editor) |
| `rpv` | Ruztpi Picture Viewer | [oldraspi-picviewer](https://github.com/dev-sutriadi/oldraspi-picviewer) |
| `rdrawen` | Ruztpi Drawen, papan tulis vektor dengan dukungan pena XInput 2 | [oldraspi-drawen](https://github.com/dev-sutriadi/oldraspi-drawen) |
| `rpaint` | Ruztpi Paint: gambar piksel dan screenshot | [oldraspi-paint](https://github.com/dev-sutriadi/oldraspi-paint) |
| `rbrowse` | Ruztpi Browser | [oldraspi-browser-mini](https://github.com/dev-sutriadi/oldraspi-browser-mini) |
| `rsol` | Ruztpi Solitaire (Klondike & FreeCell) | [oldraspi-solitaire](https://github.com/dev-sutriadi/oldraspi-solitaire) |
| `rblocks` | Ruztpi Blocks (sebelumnya `rtetris`) | [oldraspi-blocks](https://github.com/dev-sutriadi/oldraspi-blocks) |
| `rmberry` | Ruztpi Marberry: game platformer retro | [oldraspi-marberry](https://github.com/dev-sutriadi/oldraspi-marberry) |
| `rpdf` | Ruztpi PDF: pembaca PDF (perlu repo `community` untuk `mupdf-tools`) | [oldraspi-pdfapp](https://github.com/dev-sutriadi/oldraspi-pdfapp) |
| `rclock` | Ruztpi Clock: jam, kalender, dan alarm | [oldraspi-clock](https://github.com/dev-sutriadi/oldraspi-clock) |
| `rapk` | Ruztpi APK Manager: daftar, pasang, dan hapus paket Ruztpi dan Alpine | [oldraspi-apkman](https://github.com/dev-sutriadi/oldraspi-apkman) |
| `rmail` | Ruztpi Mail: email lewat IMAP dan SMTP | [oldraspi-mailclient](https://github.com/dev-sutriadi/oldraspi-mailclient) |
| `rtask` | Ruztpi Task Manager: pantau CPU/RAM dan tutup aplikasi macet | [oldraspi-taskman](https://github.com/dev-sutriadi/oldraspi-taskman) |
| `rdisk` | Ruztpi Disk: pasang dan lepas USB dengan aman, lihat sisa ruang | [oldraspi-diskman](https://github.com/dev-sutriadi/oldraspi-diskman) |
| `rplay` | Ruztpi Player: pemutar musik MP3 dan Ogg | [oldraspi-mediaplayer](https://github.com/dev-sutriadi/oldraspi-mediaplayer) |
| `ruztpi-wordcraft` | Ruztpi WordCraft: pengolah kata bergaya Office 98, DOCX/ODT/PDF | [wordcraft-lite](https://github.com/isutriadi/wordcraft-lite) |
| `ruztpi-gridcraft` | Ruztpi GridCraft: lembar kerja bergaya Office 98, XLSX/CSV | [gridcraft-lite](https://github.com/isutriadi/gridcraft-lite) |
| `ruztpi-deckcraft` | Ruztpi DeckCraft: presentasi bergaya Office 2000, PPTX/ODP/PDF | [deckcraft-lite](https://github.com/isutriadi/deckcraft-lite) |
| `ruztpi-education` | Ruztpi Education, satu peluncur untuk Matematika, Bahasa, Geografi, Sains dan Logika | [oldraspi-education](https://github.com/dev-sutriadi/oldraspi-education) |
| `rtype` | Ruztpi Typing: belajar mengetik sepuluh jari, dengan permainan dan rekor | [oldraspi-rtype](https://github.com/dev-sutriadi/oldraspi-rtype) |
| `rarena` | Ruztpi Arena: latihan mouse dan keyboard bergaya FPS | [oldraspi-fpshoot](https://github.com/dev-sutriadi/oldraspi-fpshoot) |
| `rshoot` | Ruztpi Shoot: tembak hewan berbisa 2D, dengan pena atau mouse | [oldraspi-fpshoot](https://github.com/dev-sutriadi/oldraspi-fpshoot) |
| `rangkasa` | Ruztpi Angkasa: tembak pesawat menyamping dengan hanggar upgrade | [oldraspi-fpshoot](https://github.com/dev-sutriadi/oldraspi-fpshoot) |
| `rlaga` | Ruztpi Laga: game fighting satu atau dua pemain | [oldraspi-fpshoot](https://github.com/dev-sutriadi/oldraspi-fpshoot) |
| `rjigcard` | Ruztpi JigCard: susun kartu bergambar | [oldraspi-jigcard](https://github.com/dev-sutriadi/oldraspi-jigcard) |
| `rshare` | Ruztpi Berbagi: berbagi folder lewat browser dan Samba | [oldraspi-share](https://github.com/dev-sutriadi/oldraspi-share) |
| `rquran` | Ruztpi Al-Qur'an: teks Tanzil dan terjemahan QuranEnc, tanpa internet | [oldraspi-quran](https://github.com/dev-sutriadi/oldraspi-quran) |
| `rvkbd` | Ruztpi Virtual Keyboard: keyboard di layar | [oldraspi-vkeyboard](https://github.com/dev-sutriadi/oldraspi-vkeyboard) |
| `rgpio` | Ruztpi GPIO: coba LED, tombol, dan buzzer di breadboard | [oldraspi-gpio](https://github.com/dev-sutriadi/oldraspi-gpio) |
| `epson-inkjet-printer-escpr` | Driver Epson dari Alpine, diperbaiki agar tidak mencetak kosong dengan CUPS 2.4.21 (dipasang otomatis oleh Control Panel) | [resep](../../tree/repo/main/epson-inkjet-printer-escpr) |

## Memakai repo ini di Raspberry Pi

Jalankan di Pi (Alpine 3.25 armhf):

```sh
# 1. Pasang kunci publik penanda tangan repo
sudo wget -O /etc/apk/keys/sutriadi-apkrepo.rsa.pub https://apkrepo.sutriadi.com/sutriadi-apkrepo.rsa.pub

# 2. Tambahkan repo
echo https://apkrepo.sutriadi.com/v3.25/main | sudo tee -a /etc/apk/repositories

# 3. Perbarui indeks dan pasang aplikasi
sudo apk update
sudo apk add rdesk rfm rcalc rcontrol rterm rpad rpv rpaint rbrowse rsol rblocks rmberry rpdf rclock rapk rmail rtask rdisk rplay ruztpi-wordcraft ruztpi-gridcraft ruztpi-deckcraft ruztpi-education rtype rarena rshare rquran rvkbd rjigcard rshoot rangkasa rlaga rgpio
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
