# System Monitor (`cool-sysmon`)

_Look inspired by the iRiS desktop faces of [iNiR](https://github.com/snowarch/inir) by snowarch. Not part of, or endorsed by, iNiR or iRiS._

Rings for CPU, RAM, GPU and temperature; a ring turns to the highlight colour at 80 % (or 80 °C).
Click to open **Mission Center**.

`bin/sysmon` (python3) runs while the widget is loaded and prints one line every 2 s. It reads `/proc/stat`,
`/proc/meminfo`, `/sys/class/hwmon` and `/sys/class/drm`. It asks `nvidia-smi` only when the NVIDIA card is
already awake, so it never wakes a sleeping dGPU. Writes nothing, no network.

Settings: Show on (monitor), Size, GPU (Busiest / NVIDIA / AMD), Temperature (CPU / GPU), Material,
Tint colour, Glass tint, Corners, Blur behind.
