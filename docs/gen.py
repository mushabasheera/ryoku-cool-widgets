#!/usr/bin/env python3
# Builds docs/widgets.md: hand-written notes per widget + a settings table read from each manifest.
# Run from the repo root after changing a manifest: python3 docs/gen.py
import json, os

ORDER = ["iris-clock", "iris-weather", "iris-calendar", "iris-date", "iris-tasks", "iris-controls",
         "iris-uptime", "iris-screentime", "iris-countdown", "iris-pomodoro", "iris-nowplaying",
         "iris-sysmon", "iris-batteries", "iris-launch"]
COMMON = {"monitor", "style", "tint", "plate", "radius", "blur"}

NOTES = {
"iris-clock": dict(
  what="Jam analog bergaya iRiS (angka, tick, jarum jam/menit, jarum detik ungu) atau jam digital besar.",
  use=["**Klik** → buka **GNOME Clocks** (alarm, timer, stopwatch, jam dunia).",
       "Jarum detik bergerak **halus (sweep)** seperti jam analog sungguhan; bisa diganti ke gaya *Tick*."],
  data="Jam sistem. Tidak memakai internet.",
  needs="GNOME Clocks (`org.gnome.clocks`, Flatpak)."),
"iris-weather": dict(
  what="Cuaca sekarang (suhu, kondisi, terasa seperti, tertinggi/terendah), prakiraan per jam dan 5 hari.",
  use=["**Klik** → buka **GNOME Weather**.",
       "Lokasi diambil dari kota yang kamu tambahkan di GNOME Weather — tambahkan kotamu di sana dulu."],
  data="[Open-Meteo](https://open-meteo.com) (gratis, tanpa akun). Disegarkan tiap 15 menit (bisa diatur); "
       "kalau offline, data terakhir tetap ditampilkan.",
  needs="GNOME Weather (`org.gnome.Weather`, Flatpak), koneksi internet."),
"iris-calendar": dict(
  what="Kalender satu bulan dengan lingkaran hari ini, titik di tanggal yang ada acara, dan acara terdekat.",
  use=["**Klik** → buka **GNOME Calendar**.",
       "**Scroll** di atas widget → bulan berikutnya / sebelumnya; kembali ke bulan ini setelah 30 detik.",
       "Ukuran *Large* punya tombol panah ‹ ›."],
  data="Acara yang disimpan GNOME Calendar (`~/.local/share/evolution/calendar/`), dicek tiap menit.",
  needs="GNOME Calendar (`org.gnome.Calendar`) + paket `evolution-data-server` (supaya Calendar bisa menyimpan acara), `python-dateutil`."),
"iris-date": dict(
  what="Hari (ungu), tanggal besar, bulan & tahun, dan bar progres tahun (\"Day 334\").",
  use=["**Klik** → buka **GNOME Calendar**."],
  data="Jam sistem.",
  needs="GNOME Calendar."),
"iris-tasks": dict(
  what="Daftar tugas dari **Errands**, dengan jumlah tugas yang belum selesai.",
  use=["**Klik lingkaran** di depan tugas → centang/batal centang; **langsung tersinkron ke Errands**, dan "
       "sebaliknya (perubahan di Errands muncul di widget dalam ±3 detik).",
       "**Klik nama list** (\"All lists\") atau scroll di atasnya → pilih list yang ditampilkan (semua list atau satu list).",
       "**Klik di tempat lain** → buka **Errands** (untuk menambah/mengedit tugas).",
       "**Scroll** di daftar tugas kalau tugasnya banyak.",
       "Catatan: tugas yang belum selesai selalu di atas, jadi urutan bisa bergeser setelah dicentang."],
  data="File list Errands (`~/.var/app/io.github.mrvladus.List/data/errands/calendars/*.ics`). Saat mencentang, "
       "Errands ditutup sebentar, file diubah dengan aman, lalu Errands dibuka lagi seperti semula (dengan jendela "
       "atau di latar belakang).",
  needs="Errands (`io.github.mrvladus.List`, Flatpak)."),
"iris-controls": dict(
  what="Kontrol cepat: Wi-Fi, Bluetooth, Game mode, Night light, dan slider volume.",
  use=["**Tap** tombol → nyalakan/matikan.",
       "**Tahan** tombol → buka pengaturannya: Wi-Fi/Bluetooth → Ryoku Settings › Connections, "
       "Game mode → Graphics & Power, Night light → Displays.",
       "**Volume**: geser atau scroll; tap ikon speaker untuk mute; tahan ikon untuk mixer (pavucontrol).",
       "**Game mode** adalah Game Mode Ryoku yang asli (`ryoku-cmd-game-mode`): profil daya performance, "
       "deep idle CPU mati, efek compositor (blur/animasi) mati. Hanya saat dicolok listrik.",
       "*Focus/Jangan Ganggu* tidak tersedia: Ryoku tidak menyediakan cara bagi plugin untuk mengubahnya."],
  data="Daemon Ryoku (`ryoku-shell.sock`) untuk Wi-Fi & Night light, BlueZ untuk Bluetooth, PipeWire untuk volume.",
  needs="Ryoku. Opsional: `pavucontrol` (mixer)."),
"iris-uptime": dict(
  what="Berapa lama PC menyala (\"5h 20min\"), sejak kapan, dan hari ke berapa sesi ini.",
  use=["**Klik** → buka **Mission Center** (seperti Task Manager: CPU, RAM, GPU, disk, proses)."],
  data="`/proc/uptime`, tiap 30 detik.",
  needs="Mission Center (`io.missioncenter.MissionCenter`, Flatpak)."),
"iris-screentime": dict(
  what="Waktu layar hari ini: total, grafik per jam, aplikasi teratas, aplikasi yang sedang dipakai.",
  use=["**Klik** → ganti tampilan: **Today** → **Top apps** (waktu per aplikasi) → **This week** (7 hari + rata-rata). "
       "Kembali ke Today setelah 30 detik."],
  data="Catatan screen time iRiS bawaan Ryoku (`~/.local/state/quickshell/ryoku/inir/screentime/`). "
       "Pencatat Screen Time di Ryoku harus aktif.",
  needs="Ryoku dengan Screen Time aktif."),
"iris-countdown": dict(
  what="Hitung mundur ke hal terdekat: tugas Errands yang punya **tanggal jatuh tempo** dan acara GNOME Calendar. "
       "Hari untuk acara seharian, lalu jam/menit kalau sudah dekat; tugas yang lewat jadi *Overdue* (ungu).",
  use=["**Scroll** → lihat hal berikutnya (kembali ke yang terdekat setelah 30 detik).",
       "**Klik** → buka Errands (kalau tugas) atau GNOME Calendar (kalau acara).",
       "Ukuran *Medium* menampilkan daftar *Up next*.",
       "Untuk menambah: beri *due date* pada tugas di Errands, atau buat acara di GNOME Calendar."],
  data="File Errands dan kalender GNOME, dicek tiap menit.",
  needs="Errands dan/atau GNOME Calendar."),
"iris-pomodoro": dict(
  what="Timer Pomodoro: fokus → istirahat pendek → (tiap beberapa ronde) istirahat panjang, dengan cincin progres "
       "(ungu saat fokus, biru saat istirahat).",
  use=["**Klik** → mulai / jeda. **Tahan** → reset ke ronde pertama.",
       "Ukuran *Medium* punya tombol reset / play / skip dan titik ronde.",
       "Saat satu fase selesai: **chime** + notifikasi. Mengganti pilihan *Chime* atau *Chime volume* "
       "memutar suaranya sekali sebagai preview.",
       "Atur durasi di menu: *Focus*, *Short break*, *Long break*, *Rounds before long break*."],
  data="Tidak membaca apa pun. Timer hidup di service plugin, jadi tidak ter-reset saat widget digeser.",
  needs="`pw-play` (PipeWire) dan `notify-send` (libnotify)."),
"iris-nowplaying": dict(
  what="Lagu/video yang sedang diputar: cover, judul, artis, progres, tombol prev / play-pause / next.",
  use=["**Klik kartu** → munculkan jendela pemutar.",
       "**Scroll** → ganti pemutar kalau ada lebih dari satu.",
       "Bekerja dengan semua pemutar MPRIS: Spotify, YouTube/YouTube Music di browser, mpv, VLC, dll."],
  data="MPRIS lewat D-Bus. Cover hanya dari file lokal yang dikirim pemutar (tidak mengunduh dari internet).",
  needs="—"),
"iris-sysmon": dict(
  what="Empat cincin: CPU, RAM, GPU, dan suhu. Cincin jadi ungu di atas 80% / 80 °C.",
  use=["**Klik** → buka **Mission Center**.",
       "Pilih GPU (*Busiest*, NVIDIA, AMD) dan sumber suhu (CPU/GPU) di menu."],
  data="`/proc`, `/sys` tiap 2 detik. GPU NVIDIA dibaca dengan `nvidia-smi` **hanya kalau kartunya sedang aktif**, "
       "jadi tidak membangunkan dGPU yang tidur.",
  needs="Mission Center. Opsional: `nvidia-smi` (driver NVIDIA) untuk GPU NVIDIA."),
"iris-batteries": dict(
  what="Baterai semua perangkat, yang paling rendah di atas: headset/mouse/keyboard/controller Bluetooth, "
       "laptop, dan HP yang dipasangkan lewat fitur Phone Ryoku. Ungu di 20% ke bawah, ikon petir saat mengisi.",
  use=["**Klik** → Ryoku Settings › Connections (untuk memasangkan perangkat Bluetooth)."],
  data="UPower, dan status KDE Connect dari shell Ryoku (tiap menit).",
  needs="Perangkat Bluetooth yang melaporkan baterai, atau HP lewat fitur Phone Ryoku."),
"iris-launch": dict(
  what="Ikon aplikasi untuk sekali klik: 8 (Medium) atau 4 (Small).",
  use=["**Klik ikon** → buka aplikasinya.",
       "**Tahan widget** → jendela pemilih: cari aplikasi, **klik untuk mencentang**. Urutan centang = urutan di widget "
       "(#1, #2, …); perubahan langsung diterapkan. *Use most used* kembali ke mode otomatis. Tutup dengan *Done* atau Esc.",
       "Tanpa pilihan, widget menampilkan aplikasi yang **paling sering kamu pakai 7 hari terakhir**."],
  data="Catatan screen time (untuk mode otomatis) dan daftar aplikasi sistem. Pilihanmu disimpan di "
       "`~/.local/state/ryoku/plugins/iris-launch/pins.json`.",
  needs="—"),
}

def fmt_default(s):
    d = s.get("default")
    if s["type"] == "choice":
        for o in s.get("options", []):
            if o["value"] == d:
                return o["label"]
    if s["type"] == "toggle":
        return "on" if d else "off"
    return "" if d is None else str(d)

def fmt_values(s):
    if s["type"] == "choice":
        return " / ".join(o["label"] for o in s["options"])
    if s["type"] == "toggle":
        return "on / off"
    if s["type"] in ("slider", "int"):
        return f"{s.get('min', '')}–{s.get('max', '')}"
    return s["type"]

out = ["# Dokumentasi widget", "",
       "Semua widget: **geser** untuk memindah, **klik kanan** untuk pengaturan. Pengaturan yang sama di semua widget "
       "ada di [bagian akhir](#pengaturan-yang-sama-di-semua-widget).", "",
       "> File ini dibuat oleh `docs/gen.py` dari `manifest.json` tiap widget.", ""]
out += ["| Widget | Id |", "|---|---|"]
for pid in ORDER:
    m = json.load(open(f"plugins/{pid}/manifest.json"))
    anchor = m["name"].lower().replace(" ", "-")
    out.append(f"| [{m['name']}](#{anchor}) | `{pid}` |")
out.append("")
for pid in ORDER:
    m = json.load(open(f"plugins/{pid}/manifest.json")); n = NOTES[pid]
    out += [f"## {m['name']}", "", f"`{pid}` · versi {m['version']}", "", n["what"], "",
            "**Cara pakai**", ""] + [f"- {u}" for u in n["use"]] + ["",
            f"**Sumber data:** {n['data']}", "", f"**Butuh:** {n['needs']}", ""]
    own = [s for s in m["metadata"]["settings"] if s["key"] not in COMMON]
    if own:
        out += ["**Pengaturan khusus**", "", "| Pengaturan | Pilihan | Default |", "|---|---|---|"]
        out += [f"| {s['label']} | {fmt_values(s)} | {fmt_default(s)} |" for s in own]
        out.append("")
    out += [f"Detail teknis (bahasa Inggris): [plugins/{pid}/README.md](../plugins/{pid}/README.md)", ""]

m = json.load(open("plugins/iris-clock/manifest.json"))
common = [s for s in m["metadata"]["settings"] if s["key"] in COMMON]
out += ["## Pengaturan yang sama di semua widget", "", "| Pengaturan | Pilihan | Default | Fungsinya |", "|---|---|---|---|"]
why = {"monitor": "Tampil di semua monitor atau satu monitor saja (dihitung dari kiri).",
       "style": "*Glass* = kartu kaca; *Clear* = tanpa kartu, hanya isi.",
       "tint": "*Theme* = warna kaca ikut tema Ryoku (seperti QS Bar); *iRiS* = hitam kebiruan iRiS.",
       "plate": "Ketebalan warna kaca (0 = bening, 0.8 = pekat).",
       "radius": "Lengkungan sudut kartu.",
       "blur": "Blur wallpaper di balik kaca (hanya untuk wallpaper gambar biasa)."}
out += [f"| {s['label']} | {fmt_values(s)} | {fmt_default(s)} | {why[s['key']]} |" for s in common]
out += ["", "Dari menu bawaan Ryoku juga ada **Size/Opacity**, **Lock** (kunci posisi), **Hide**, dan **Colour** "
        "(*Auto* = warna aksen ikut tema; *Custom* = pilih sendiri; default di repo ini: warna iRiS biru/ungu).", ""]
open("docs/widgets.md", "w").write("\n".join(out))
print("wrote docs/widgets.md", sum(1 for _ in open("docs/widgets.md")), "lines")
