<div align="center">

# Kiln Welcome

**The first window you see on [Kiln Linux](https://github.com/kilnlinux/Kiln-Linux).**

A small Qt 6 app that opens at login and points you to the few things worth doing
first: install Kiln, add software, update, check your displays, pick a look.
Then it gets out of your way.

[MIT](LICENSE) · Qt 6 · QML · pre-alpha

<img src="docs/welcome.png" width="640" alt="Kiln Welcome on an installed system: the Kiln logo, 'Welcome to Kiln Linux', and buttons for Software & modules, Check for updates, Kernels, Displays and Appearance">

</div>

## What it shows

Kiln Welcome knows whether it is running from the live USB or from an installed
system, and only offers what makes sense there.

| Button | Live USB | Installed | Opens |
|---|:-:|:-:|---|
| **Install Kiln** | ✓ | | the Calamares installer |
| **Software & modules** | ✓ | ✓ | [Kiln Hub](https://github.com/kilnlinux/control-hub), Apps page |
| **Check for updates** | | ✓ | Kiln Hub, Updates page |
| **Kernels** | | ✓ | Kiln Hub, Kernels page |
| **Displays** | ✓ | ✓ | Plasma's display settings |
| **Appearance** | ✓ | ✓ | Plasma's global theme settings |

Every button opens a real tool; Kiln Welcome changes nothing on its own. The
footer links to the Kiln website and the Arch Wiki.

<details>
<summary>On the live USB</summary>

<img src="docs/welcome-live.png" width="640" alt="Kiln Welcome on the live system, with 'Install Kiln' as the first button and a note that nothing is installed until you choose Install">

</details>

These screenshots were rendered off-screen with Qt's default style. On Kiln the
app uses Plasma's Breeze style and Kiln's Mars colours.

## Show at login

Kiln Welcome is installed to `/etc/xdg/autostart`, so it opens at every login
until you untick **Show at login**. That writes a per-user override to
`~/.config/autostart/kiln-welcome.desktop`; tick it again to bring it back.
On the live USB it always opens.

## Requirements

- Qt 6.5 or newer (`qt6-base`, `qt6-declarative`)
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
welcome/Main.qml   the interface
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

[MIT](LICENSE). Kiln Welcome uses Qt, which keeps its own licence (LGPL).
