<div align="center">

# Kiln Welcome

**The first window you see on [Kiln Linux](https://github.com/kilnlinux/Kiln-Linux).**

A short tour over a 3D Mars. Every slide turns the planet to a new landmark,
from Valles Marineris to Olympus Mons, while it explains how Kiln works; the last
slide sets up your screens and look. On the live USB the main button is
**Install Kiln** and the tour is optional.

[MIT](LICENSE) · Qt 6 · QML · pre-alpha

<img src="docs/welcome.png" width="760" alt="Kiln Welcome: 'Welcome to Kiln' on the left; on the right a lit 3D Mars turned to Valles Marineris, with page dots and a Get started button">

</div>

## The tour

| Slide | Landmark | Button |
|---|---|---|
| Welcome to Kiln | Valles Marineris | Get started (Install Kiln on the live USB) |
| Everything in one place | Tharsis Montes | Open [Kiln Hub](https://github.com/kilnlinux/control-hub) |
| Whole features, one switch | Olympus Mons | Browse modules |
| Updates on your terms | Jezero Crater | Check for updates (installed systems) |
| Power when you want it | Gale Crater | |
| Make it yours | Hellas Planitia | Displays, Appearance, Show at login; Done (Install Kiln on the live USB) |

Next/Back, the page dots, the arrow keys and Esc all work. Every button opens a
real tool; Kiln Welcome changes nothing on its own.

<details>
<summary>More slides</summary>

<img src="docs/slide-modules.png" width="760" alt="Slide 'Whole features, one switch' with the globe turned to Olympus Mons">
<img src="docs/slide-setup.png" width="760" alt="Slide 'Make it yours' with Displays and Appearance rows, a Show this at login checkbox, and the globe over Hellas Planitia">

</details>

### The globe

`welcome/globe.frag` draws Mars as a lit sphere, pixel by pixel, from an
equirectangular map, with a thin dusty atmosphere at the edge. A shader keeps
the app small: Qt Quick 3D would be a 22 MB dependency for one sphere. The map
(`welcome/mars.jpg`, 4096×2048) is the Viking MDIM 2.1 colour mosaic by
NASA / JPL / USGS, which is in the public domain.

The look follows the Kiln desktop (glass, minimal, Material 3): the text sits
on a glass card that blurs the globe behind it, in Instrument Sans from
`/usr/share/fonts/kiln` (the default sans if it is missing), with colours from
Kiln's Material 3 palette. Screenshots were rendered on a headless compositor.

## Show at login

Kiln Welcome is installed to `/etc/xdg/autostart`, so it opens at every login
until you untick **Show at login**. That writes a per-user override to
`~/.config/autostart/kiln-welcome.desktop`; tick it again to bring it back.
On the live USB it always opens.

## Requirements

- Qt 6.5 or newer (`qt6-base`, `qt6-declarative`; `qt6-shadertools` to build)
- To be useful, the tools its buttons open: `kiln-hub`, `calamares` (live USB
  only), and Plasma's `kcmshell6` and `systemsettings`

If a tool is missing, the app says it could not start it instead of failing
silently.

## Build

```sh
cmake -S . -B build -G Ninja -DCMAKE_INSTALL_PREFIX=/usr
cmake --build build
./build/kiln-welcome
sudo cmake --install build       # binary, menu entry, and /etc/xdg/autostart entry
```

## Layout

```
welcome/Main.qml   the tour
welcome/globe.frag the 3D Mars shader
welcome/mars.jpg   the Mars map (public domain)
welcome/main.cpp   starts the app
common/runner.*    starts tools, detects the live system, handles "Show at login"
data/              desktop entry (also used for autostart)
docs/              screenshots
```

`common/` is shared with Kiln Hub and kept the same in both repositories.

## Status

Pre-alpha, like Kiln itself. It runs on the Kiln live ISO; the installed-system
view has not been tested on a real install yet. Bugs and ideas go to the
[Kiln Linux issue tracker](https://github.com/kilnlinux/Kiln-Linux/issues).

## License

[MIT](LICENSE). Kiln Welcome uses Qt, which keeps its own licence (LGPL). The
Mars map is public domain (NASA / JPL / USGS).
