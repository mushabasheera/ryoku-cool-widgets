# Weather (`cool-weather`)

_Look inspired by the iRiS desktop faces of [iNiR](https://github.com/snowarch/inir) by snowarch. Not part of, or endorsed by, iNiR or iRiS._

A weather face for the Ryoku desktop. Click it to open **GNOME Weather** (`org.gnome.Weather`).

**Data:** [Open-Meteo](https://open-meteo.com) (ECMWF, DWD and other national models; no key needed).
**Place:** the first location you add in GNOME Weather, so the widget and the app always agree.
Until you add one, it uses the city the iRiS weather face last looked up; with neither, it asks you to add a city in GNOME Weather.

Settings: Size (Small: now; Medium: plus hours; Large: plus 5 days), Units, Refresh (min), Place name,
Material, Glass tint, Corners.

What it does:
- runs `bin/weather-fetch` (python3) every *Refresh* minutes. It reads the GNOME Weather settings keyfile
  (`~/.var/app/org.gnome.Weather/config/glib-2.0/settings/keyfile`) and the iRiS weather cache;
- talks to `api.open-meteo.com` and `geocoding-api.open-meteo.com`. It sends only coordinates or a place name;
- writes its cache to `$XDG_CACHE_HOME/ryoku/plugins/cool-weather/`;
- runs `flatpak run org.gnome.Weather` when you click.
