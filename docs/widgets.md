# Dokumentasi widget

Semua widget: **geser** untuk memindah, **klik kanan** untuk pengaturan. Pengaturan yang sama di semua widget ada di [bagian akhir](#pengaturan-yang-sama-di-semua-widget).

> File ini dibuat oleh `docs/gen.py` dari `manifest.json` tiap widget.

| Widget | Id |
|---|---|
| [Clock](#clock) | `iris-clock` |
| [Weather](#weather) | `iris-weather` |
| [Calendar](#calendar) | `iris-calendar` |
| [Date](#date) | `iris-date` |
| [Tasks](#tasks) | `iris-tasks` |
| [Controls](#controls) | `iris-controls` |
| [Uptime](#uptime) | `iris-uptime` |
| [Screen Time](#screen-time) | `iris-screentime` |
| [Countdown](#countdown) | `iris-countdown` |
| [Pomodoro](#pomodoro) | `iris-pomodoro` |
| [Now Playing](#now-playing) | `iris-nowplaying` |
| [System Monitor](#system-monitor) | `iris-sysmon` |
| [Batteries](#batteries) | `iris-batteries` |
| [Quick Launch](#quick-launch) | `iris-launch` |

## Clock

`iris-clock` · versi 1.5.1

Jam analog bergaya iRiS (angka, tick, jarum jam/menit, jarum detik ungu) atau jam digital besar.

**Cara pakai**

- **Klik** → buka **GNOME Clocks** (alarm, timer, stopwatch, jam dunia).
- Jarum detik bergerak **halus (sweep)** seperti jam analog sungguhan; bisa diganti ke gaya *Tick*.

**Sumber data:** Jam sistem. Tidak memakai internet.

**Butuh:** GNOME Clocks (`org.gnome.clocks`, Flatpak).

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small / Medium | Small |
| Face | Analog / Digital | Analog |
| Second hand | on / off | on |
| Second hand motion | Smooth sweep / Tick | Smooth sweep |
| 24-hour time | on / off | on |

Detail teknis (bahasa Inggris): [plugins/iris-clock/README.md](../plugins/iris-clock/README.md)

## Weather

`iris-weather` · versi 1.4.0

Cuaca sekarang (suhu, kondisi, terasa seperti, tertinggi/terendah), prakiraan per jam dan 5 hari.

**Cara pakai**

- **Klik** → buka **GNOME Weather**.
- Lokasi diambil dari kota yang kamu tambahkan di GNOME Weather — tambahkan kotamu di sana dulu.

**Sumber data:** [Open-Meteo](https://open-meteo.com) (gratis, tanpa akun). Disegarkan tiap 15 menit (bisa diatur); kalau offline, data terakhir tetap ditampilkan.

**Butuh:** GNOME Weather (`org.gnome.Weather`, Flatpak), koneksi internet.

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small / Medium / Large | Small |
| Units | °C / °F | °C |
| Refresh (min) | 5–60 | 15 |
| Place name | on / off | on |

Detail teknis (bahasa Inggris): [plugins/iris-weather/README.md](../plugins/iris-weather/README.md)

## Calendar

`iris-calendar` · versi 1.5.0

Kalender satu bulan dengan lingkaran hari ini, titik di tanggal yang ada acara, dan acara terdekat.

**Cara pakai**

- **Klik** → buka **GNOME Calendar**.
- **Scroll** di atas widget → bulan berikutnya / sebelumnya; kembali ke bulan ini setelah 30 detik.
- Ukuran *Large* punya tombol panah ‹ ›.

**Sumber data:** Acara yang disimpan GNOME Calendar (`~/.local/share/evolution/calendar/`), dicek tiap menit.

**Butuh:** GNOME Calendar (`org.gnome.Calendar`) + paket `evolution-data-server` (supaya Calendar bisa menyimpan acara), `python-dateutil`.

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small / Medium / Large | Medium |
| Week starts | Monday / Sunday | Monday |
| Days of other months | on / off | on |

Detail teknis (bahasa Inggris): [plugins/iris-calendar/README.md](../plugins/iris-calendar/README.md)

## Date

`iris-date` · versi 1.4.0

Hari (ungu), tanggal besar, bulan & tahun, dan bar progres tahun ("Day 334").

**Cara pakai**

- **Klik** → buka **GNOME Calendar**.

**Sumber data:** Jam sistem.

**Butuh:** GNOME Calendar.

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Weekday | on / off | on |
| Year | on / off | on |
| Year progress | on / off | on |

Detail teknis (bahasa Inggris): [plugins/iris-date/README.md](../plugins/iris-date/README.md)

## Tasks

`iris-tasks` · versi 0.8.0

Daftar tugas dari **Errands**, dengan jumlah tugas yang belum selesai.

**Cara pakai**

- **Klik lingkaran** di depan tugas → centang/batal centang; **langsung tersinkron ke Errands**, dan sebaliknya (perubahan di Errands muncul di widget dalam ±3 detik).
- **Klik nama list** ("All lists") atau scroll di atasnya → pilih list yang ditampilkan (semua list atau satu list).
- **Klik di tempat lain** → buka **Errands** (untuk menambah/mengedit tugas).
- **Scroll** di daftar tugas kalau tugasnya banyak.
- Catatan: tugas yang belum selesai selalu di atas, jadi urutan bisa bergeser setelah dicentang.

**Sumber data:** File list Errands (`~/.var/app/io.github.mrvladus.List/data/errands/calendars/*.ics`). Saat mencentang, Errands ditutup sebentar, file diubah dengan aman, lalu Errands dibuka lagi seperti semula (dengan jendela atau di latar belakang).

**Butuh:** Errands (`io.github.mrvladus.List`, Flatpak).

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small / Medium / Large | Medium |
| Show finished tasks | on / off | on |
| List colour dots | on / off | on |

Detail teknis (bahasa Inggris): [plugins/iris-tasks/README.md](../plugins/iris-tasks/README.md)

## Controls

`iris-controls` · versi 1.3.0

Kontrol cepat: Wi-Fi, Bluetooth, Game mode, Night light, dan slider volume.

**Cara pakai**

- **Tap** tombol → nyalakan/matikan.
- **Tahan** tombol → buka pengaturannya: Wi-Fi/Bluetooth → Ryoku Settings › Connections, Game mode → Graphics & Power, Night light → Displays.
- **Volume**: geser atau scroll; tap ikon speaker untuk mute; tahan ikon untuk mixer (pavucontrol).
- **Game mode** adalah Game Mode Ryoku yang asli (`ryoku-cmd-game-mode`): profil daya performance, deep idle CPU mati, efek compositor (blur/animasi) mati. Hanya saat dicolok listrik.
- *Focus/Jangan Ganggu* tidak tersedia: Ryoku tidak menyediakan cara bagi plugin untuk mengubahnya.

**Sumber data:** Daemon Ryoku (`ryoku-shell.sock`) untuk Wi-Fi & Night light, BlueZ untuk Bluetooth, PipeWire untuk volume.

**Butuh:** Ryoku. Opsional: `pavucontrol` (mixer).

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small (toggles only) / Medium | Medium |

Detail teknis (bahasa Inggris): [plugins/iris-controls/README.md](../plugins/iris-controls/README.md)

## Uptime

`iris-uptime` · versi 1.2.0

Berapa lama PC menyala ("5h 20min"), sejak kapan, dan hari ke berapa sesi ini.

**Cara pakai**

- **Klik** → buka **Mission Center** (seperti Task Manager: CPU, RAM, GPU, disk, proses).

**Sumber data:** `/proc/uptime`, tiap 30 detik.

**Butuh:** Mission Center (`io.missioncenter.MissionCenter`, Flatpak).

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Start time | on / off | on |
| Session day | on / off | on |

Detail teknis (bahasa Inggris): [plugins/iris-uptime/README.md](../plugins/iris-uptime/README.md)

## Screen Time

`iris-screentime` · versi 1.2.0

Waktu layar hari ini: total, grafik per jam, aplikasi teratas, aplikasi yang sedang dipakai.

**Cara pakai**

- **Klik** → ganti tampilan: **Today** → **Top apps** (waktu per aplikasi) → **This week** (7 hari + rata-rata). Kembali ke Today setelah 30 detik.

**Sumber data:** Catatan screen time iRiS bawaan Ryoku (`~/.local/state/quickshell/ryoku/inir/screentime/`). Pencatat Screen Time di Ryoku harus aktif.

**Butuh:** Ryoku dengan Screen Time aktif.

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small / Medium / Large | Medium |

Detail teknis (bahasa Inggris): [plugins/iris-screentime/README.md](../plugins/iris-screentime/README.md)

## Countdown

`iris-countdown` · versi 1.1.0

Hitung mundur ke hal terdekat: tugas Errands yang punya **tanggal jatuh tempo** dan acara GNOME Calendar. Hari untuk acara seharian, lalu jam/menit kalau sudah dekat; tugas yang lewat jadi *Overdue* (ungu).

**Cara pakai**

- **Scroll** → lihat hal berikutnya (kembali ke yang terdekat setelah 30 detik).
- **Klik** → buka Errands (kalau tugas) atau GNOME Calendar (kalau acara).
- Ukuran *Medium* menampilkan daftar *Up next*.
- Untuk menambah: beri *due date* pada tugas di Errands, atau buat acara di GNOME Calendar.

**Sumber data:** File Errands dan kalender GNOME, dicek tiap menit.

**Butuh:** Errands dan/atau GNOME Calendar.

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small / Medium (with up next) | Small |
| Count down to | Errands + Calendar / Errands deadlines / Calendar events | Errands + Calendar |

Detail teknis (bahasa Inggris): [plugins/iris-countdown/README.md](../plugins/iris-countdown/README.md)

## Pomodoro

`iris-pomodoro` · versi 1.2.0

Timer Pomodoro: fokus → istirahat pendek → (tiap beberapa ronde) istirahat panjang, dengan cincin progres (ungu saat fokus, biru saat istirahat).

**Cara pakai**

- **Klik** → mulai / jeda. **Tahan** → reset ke ronde pertama.
- Ukuran *Medium* punya tombol reset / play / skip dan titik ronde.
- Saat satu fase selesai: **chime** + notifikasi. Mengganti pilihan *Chime* atau *Chime volume* memutar suaranya sekali sebagai preview.
- Atur durasi di menu: *Focus*, *Short break*, *Long break*, *Rounds before long break*.

**Sumber data:** Tidak membaca apa pun. Timer hidup di service plugin, jadi tidak ter-reset saat widget digeser.

**Butuh:** `pw-play` (PipeWire) dan `notify-send` (libnotify).

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small / Medium (with buttons) | Small |
| Focus (min) | 1–180 | 25 |
| Short break (min) | 1–60 | 5 |
| Long break (min) | 1–90 | 15 |
| Rounds before long break | 1–12 | 4 |
| Start next phase automatically | on / off | off |
| Chime | Bell / Complete / Alarm / Soft / Off | Bell |
| Chime volume | 0–1 | 0.8 |

Detail teknis (bahasa Inggris): [plugins/iris-pomodoro/README.md](../plugins/iris-pomodoro/README.md)

## Now Playing

`iris-nowplaying` · versi 1.1.0

Lagu/video yang sedang diputar: cover, judul, artis, progres, tombol prev / play-pause / next.

**Cara pakai**

- **Klik kartu** → munculkan jendela pemutar.
- **Scroll** → ganti pemutar kalau ada lebih dari satu.
- Bekerja dengan semua pemutar MPRIS: Spotify, YouTube/YouTube Music di browser, mpv, VLC, dll.

**Sumber data:** MPRIS lewat D-Bus. Cover hanya dari file lokal yang dikirim pemutar (tidak mengunduh dari internet).

**Butuh:** —

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small / Medium | Medium |

Detail teknis (bahasa Inggris): [plugins/iris-nowplaying/README.md](../plugins/iris-nowplaying/README.md)

## System Monitor

`iris-sysmon` · versi 1.1.0

Empat cincin: CPU, RAM, GPU, dan suhu. Cincin jadi ungu di atas 80% / 80 °C.

**Cara pakai**

- **Klik** → buka **Mission Center**.
- Pilih GPU (*Busiest*, NVIDIA, AMD) dan sumber suhu (CPU/GPU) di menu.

**Sumber data:** `/proc`, `/sys` tiap 2 detik. GPU NVIDIA dibaca dengan `nvidia-smi` **hanya kalau kartunya sedang aktif**, jadi tidak membangunkan dGPU yang tidur.

**Butuh:** Mission Center. Opsional: `nvidia-smi` (driver NVIDIA) untuk GPU NVIDIA.

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small / Medium | Medium |
| GPU | Busiest / NVIDIA / AMD | Busiest |
| Temperature | CPU / GPU | CPU |

Detail teknis (bahasa Inggris): [plugins/iris-sysmon/README.md](../plugins/iris-sysmon/README.md)

## Batteries

`iris-batteries` · versi 1.1.0

Baterai semua perangkat, yang paling rendah di atas: headset/mouse/keyboard/controller Bluetooth, laptop, dan HP yang dipasangkan lewat fitur Phone Ryoku. Ungu di 20% ke bawah, ikon petir saat mengisi.

**Cara pakai**

- **Klik** → Ryoku Settings › Connections (untuk memasangkan perangkat Bluetooth).

**Sumber data:** UPower, dan status KDE Connect dari shell Ryoku (tiap menit).

**Butuh:** Perangkat Bluetooth yang melaporkan baterai, atau HP lewat fitur Phone Ryoku.

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small / Medium | Medium |

Detail teknis (bahasa Inggris): [plugins/iris-batteries/README.md](../plugins/iris-batteries/README.md)

## Quick Launch

`iris-launch` · versi 1.2.0

Ikon aplikasi untuk sekali klik: 8 (Medium) atau 4 (Small).

**Cara pakai**

- **Klik ikon** → buka aplikasinya.
- **Tahan widget** → jendela pemilih: cari aplikasi, **klik untuk mencentang**. Urutan centang = urutan di widget (#1, #2, …); perubahan langsung diterapkan. *Use most used* kembali ke mode otomatis. Tutup dengan *Done* atau Esc.
- Tanpa pilihan, widget menampilkan aplikasi yang **paling sering kamu pakai 7 hari terakhir**.

**Sumber data:** Catatan screen time (untuk mode otomatis) dan daftar aplikasi sistem. Pilihanmu disimpan di `~/.local/state/ryoku/plugins/iris-launch/pins.json`.

**Butuh:** —

**Pengaturan khusus**

| Pengaturan | Pilihan | Default |
|---|---|---|
| Size | Small (4 apps) / Medium (8 apps) | Medium (8 apps) |
| App names | on / off | on |

Detail teknis (bahasa Inggris): [plugins/iris-launch/README.md](../plugins/iris-launch/README.md)

## Pengaturan yang sama di semua widget

| Pengaturan | Pilihan | Default | Fungsinya |
|---|---|---|---|
| Show on | All monitors / Monitor 1 (leftmost) / Monitor 2 / Monitor 3 | All monitors | Tampil di semua monitor atau satu monitor saja (dihitung dari kiri). |
| Material | Glass / Clear | Glass | *Glass* = kartu kaca; *Clear* = tanpa kartu, hanya isi. |
| Tint colour | Theme / iRiS | Theme | *Theme* = warna kaca ikut tema Ryoku (seperti QS Bar); *iRiS* = hitam kebiruan iRiS. |
| Glass tint | 0–0.8 | 0.26 | Ketebalan warna kaca (0 = bening, 0.8 = pekat). |
| Corners | 0–40 | 30 | Lengkungan sudut kartu. |
| Blur behind | on / off | on | Blur wallpaper di balik kaca (hanya untuk wallpaper gambar biasa). |

Dari menu bawaan Ryoku juga ada **Size/Opacity**, **Lock** (kunci posisi), **Hide**, dan **Colour** (*Auto* = warna aksen ikut tema; *Custom* = pilih sendiri; default di repo ini: warna iRiS biru/ungu).
