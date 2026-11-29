# Uptime (`cool-uptime`)

_Look inspired by the iRiS desktop faces of [iNiR](https://github.com/snowarch/inir) by snowarch. Not part of, or endorsed by, iNiR or iRiS._

An uptime face: how long this session has been running, when it started, and which day of the
session it is. Click it to open **Mission Center** (`io.missioncenter.MissionCenter`), which shows CPU, RAM,
GPU, disks and processes.

Settings: Show on (monitor), Start time, Session day, Material, Glass tint, Corners, Blur behind.

Reads `/proc/uptime` every 30 s. Runs `flatpak run io.missioncenter.MissionCenter` only when you click.
Writes nothing and uses no network.
