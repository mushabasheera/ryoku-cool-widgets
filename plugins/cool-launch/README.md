# Quick Launch (`cool-launch`)

_Look inspired by the iRiS desktop faces of [iNiR](https://github.com/snowarch/inir) by snowarch. Not part of, or endorsed by, iNiR or iRiS._

A tile of app icons; click one to open it. Small shows 4, Medium 8.

**Which apps:** by default, the apps you used most over the last 7 days (from the iRiS screen-time files,
refreshed every 10 minutes).

**Choose them yourself:** press and hold the tile. A window lists every app with a search box; click an app to
tick it. The first 8 ticked (4 on Small) show on the tile, in the order you ticked them, and every change
applies straight away. "Use most used" clears your picks. Esc or Done closes the window.

The picks are saved as desktop ids in `~/.local/state/ryoku/plugins/cool-launch/pins.json`, which you can also
edit by hand, e.g. `["firefox", "kitty", "org.gnome.Nautilus"]`. The widget picks the file up as soon as it is saved; delete it (or leave the list empty) to go back to
most used. Reads the screen-time day files and desktop entries; writes only pins.json (creating its folder with `mkdir -p`); no network.
Settings: Show on (monitor), Size, App names, Material, Tint colour, Glass tint, Corners, Blur behind.
