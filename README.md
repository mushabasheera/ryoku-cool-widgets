# ryoku-cool-widgets

Kumpulan **14 widget desktop** untuk [Ryoku Linux](https://ryoku.dev) dengan tampilan iRiS
(kaca buram, sudut membulat, font tipis), yang **benar-benar berfungsi**: diklik buka aplikasinya,
data diambil langsung dari aplikasi aslinya, dan semuanya bisa digeser dan diatur dari menu widget.

> *English: 14 iRiS-style desktop widgets for Ryoku Linux. Clock, weather, calendar, Errands to-dos, quick
> controls, now playing, system monitor, countdown, pomodoro and more, each wired to a real app.
> Install with `./install.sh --apps`; per-widget docs in [docs/widgets.md](docs/widgets.md).*

| Widget | Isi | Diklik |
|---|---|---|
| **Clock** | Jam analog (jarum detik halus) atau digital | GNOME Clocks |
| **Weather** | Cuaca sekarang, per jam, 5 hari (Open-Meteo) | GNOME Weather |
| **Calendar** | Kalender bulan + acara; scroll ganti bulan | GNOME Calendar |
| **Date** | Hari, tanggal, progres tahun | GNOME Calendar |
| **Tasks** | To-do dari Errands, centang sinkron dua arah | Errands |
| **Controls** | Wi-Fi, Bluetooth, Game mode, Night light, volume | tahan → pengaturannya |
| **Uptime** | Lama PC menyala | Mission Center |
| **Screen Time** | Waktu layar hari ini / aplikasi / 7 hari | ganti tampilan |
| **Countdown** | Hitung mundur ke deadline Errands / acara kalender | Errands / Calendar |
| **Pomodoro** | Timer fokus–istirahat + chime + notifikasi | mulai / jeda |
| **Now Playing** | Musik/video yang diputar (Spotify, YouTube, dll.) | munculkan pemutar |
| **System Monitor** | Cincin CPU, RAM, GPU, suhu | Mission Center |
| **Batteries** | Baterai perangkat Bluetooth, HP, laptop | pengaturan Bluetooth |
| **Quick Launch** | 8 aplikasi favorit / paling sering dipakai | buka aplikasinya |

Penjelasan lengkap tiap widget (fitur, cara pakai, pengaturan, sumber data): **[docs/widgets.md](docs/widgets.md)**.

---

## Syarat

- **Ryoku Linux** (Hyprland atau niri). Widget ini adalah *plugin desktop Ryoku*, jadi **tidak jalan di
  Hyprland polos tanpa Ryoku** — butuh shell Ryoku dan perintah `ryoku`.
- `git` dan `jq` (biasanya sudah ada).
- Opsional, untuk aplikasi yang dibuka widget: Flatpak (sudah ada di Ryoku).

## Instalasi (tutorial lengkap)

### 1. Ambil repo-nya

Buka terminal, lalu:

```bash
cd ~/Documents
git clone https://github.com/mushabasheera/ryoku-cool-widgets.git
cd ryoku-cool-widgets
```

### 2. Pasang widget + aplikasinya

```bash
./install.sh --apps
```

Perintah ini:

1. memasang aplikasi yang dibuka widget lewat Flatpak (**GNOME Clocks, Weather, Calendar, Errands,
   Mission Center**) dan paket pendukung lewat pacman (**evolution-data-server**, **python-dateutil**,
   **pavucontrol**, **libnotify**) — pacman akan meminta password sudo;
2. memeriksa (validasi) setiap widget;
3. memasang ke-14 widget dan menaruhnya rapi di kiri atas layar.

Kalau aplikasinya sudah ada atau tidak mau dipasang, cukup `./install.sh`.

Mau sebagian saja? Sebutkan namanya:

```bash
./install.sh iris-clock iris-weather iris-calendar iris-tasks
```

Lihat daftar dan status semua widget: `./install.sh --list`.

### 3. Atur di desktop

- **Geser**: tarik widget ke mana saja.
- **Atur**: klik kanan widget → menu pengaturannya (ukuran, warna kaca, monitor, dsb.).
  Bisa juga lewat **Edit widgets** di desktop.
- **Sembunyikan widget iRiS bawaan** yang mau diganti: klik kanan → *Hide*.

### 4. Setelan awal yang disarankan

| Supaya… | Lakukan |
|---|---|
| Cuaca sesuai kotamu | Buka **GNOME Weather**, tambahkan kotamu. Widget mengikutinya otomatis. |
| Tasks ada isinya | Buka **Errands**, buat list dan tugas. |
| Kalender & Countdown ada acaranya | Tambah acara di **GNOME Calendar**, atau beri *due date* di Errands. |
| Widget hanya di satu monitor | Klik kanan → **Show on** → *Monitor 1 / 2 / 3* (dihitung dari kiri). |
| Warna aksen ikut tema | Klik kanan → **Colour → Auto**. Kaca sudah ikut tema lewat **Tint colour → Theme**. |

## Update

Setelah `git pull` (atau mengubah kode sendiri):

```bash
cd ~/Documents/ryoku-cool-widgets
git pull
./install.sh --update
```

`--update` memasang ulang dari folder ini **tanpa mengubah posisi, pengaturan, dan status on/off** widget.
Bisa juga per widget: `./install.sh --update iris-pomodoro`.

## Hapus

```bash
./install.sh --uninstall              # semua widget dari repo ini
./install.sh --uninstall iris-sysmon  # satu widget
```

## Pasang ulang setelah install ulang OS

Pasang Ryoku Linux, lalu ulangi langkah 1–2. Posisi dan pengaturan widget tersimpan di
`~/.config/ryoku/plugins.json` — kalau file itu ikut kamu backup dan kembalikan, jalankan
`./install.sh --update` supaya posisi lamamu dipakai lagi.

## Masalah umum

| Gejala | Solusi |
|---|---|
| `This needs Ryoku Linux` | Installer hanya jalan di Ryoku. |
| Widget tidak muncul | `./install.sh --list` untuk cek; pastikan widget tidak di-*Hide* atau di-set ke monitor lain (**Show on**). |
| Cuaca: *Add your city in GNOME Weather* | Tambah kota di GNOME Weather. |
| GNOME Calendar tidak bisa menyimpan acara | `sudo pacman -S evolution-data-server`, lalu logout/login. |
| Now Playing tidak menampilkan waktu | Beberapa pemutar (mis. Firefox) tidak mengirim durasi; widget sengaja menyembunyikannya. |
| Widget tidak bisa digeser | Tarik dari bagian yang bukan tombol (tepi atau area kosong). |

Log shell Ryoku: `ryoku-rashin logs shell | grep iris-`.

## Untuk pengembang

Setiap widget adalah plugin Ryoku biasa di `plugins/<id>/`:

```
plugins/iris-clock/
├── manifest.json      # nama, versi, perintah yang dipakai, host internet, pengaturan
├── content/Widget.qml # tampilan
├── service/Main.qml   # logika / data (tetap hidup walau widget digeser)
├── bin/               # skrip pembantu (Python/Bash), kalau ada
└── README.md          # dokumentasi singkat (bahasa Inggris)
```

Komponen tampilan bersama (`IrisFace.qml`, `GlassBackdrop.qml`, `FaceText.qml`, `Figure.qml`, `Glyph.qml`,
`FaceHeader.qml`) disalin ke tiap plugin, karena plugin Ryoku tidak boleh saling impor.
Cek sebuah plugin dengan `ryoku plugin validate plugins/<id>`; aturan plugin ada di `plugins/<id>/AGENTS.md`.

Semua widget hanya membaca data milikmu, tidak mengirim apa pun ke internet kecuali Weather
(ke `api.open-meteo.com` dan `geocoding-api.open-meteo.com`, tanpa akun atau API key).

## Lisensi

MIT — lihat [LICENSE](LICENSE). Desain wajah widget mengikuti gaya iRiS dari Ryoku Linux.
