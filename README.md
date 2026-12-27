# Light/Dark Switch

A KDE Plasma 6 panel widget that switches the whole desktop between light and dark with one click,
GTK and Electron apps that are already open included.

Product page: <https://products.lemche.net/light-dark-switch/>

The icon is a moon in dark mode and a sun in light mode. It also follows a switch made elsewhere,
such as in Quick Settings.

## Why

Widgets that run `plasma-apply-colorscheme` change only the colour scheme. KDE's
`plasma-apply-lookandfeel` applies a whole global theme, including the light/dark preference that
Electron apps read, but it leaves the GTK theme name as it was, so GTK 3 apps can keep the old theme.
This widget applies the global theme and then sets the GTK theme through KDE's own `gtkconfig` module.

## Install

**With apt** (Kubuntu, KDE neon, Debian), from the
[LemcheNET apt repository](https://products.lemche.net/#apt), so apt keeps it up to date:

```sh
curl -fsSLo /tmp/lemchenet-archive-keyring.deb https://products.lemche.net/apt/lemchenet-archive-keyring.deb
sudo apt install /tmp/lemchenet-archive-keyring.deb
sudo apt update && sudo apt install light-dark-switch
```

The package installs the widget for every user on the machine. If you installed from source before,
run `make uninstall` first: a widget in your home folder hides the system-wide one, so updates
from apt would not show.

**From source,** for your user only, without sudo:

```sh
git clone https://github.com/LemcheNET/light-dark-switch.git
cd light-dark-switch
make install
```

`make uninstall` removes it.

Then right-click the panel, **Add Widgets**, **Light/Dark Switch**.

It needs Plasma 6 and the tools that come with it (`plasma-apply-lookandfeel`, `kreadconfig6`,
`kpackagetool6`), plus `gsettings`, `busctl` and `flock`.

## Usage

Click the widget, or give it a keyboard shortcut in its settings. If a switch fails, the icon
becomes a warning and the tooltip gives the reason.

It also works from a terminal. The package adds the command `light-dark-switch`:

```sh
light-dark-switch toggle
```

Installed from source, the same script is
`~/.local/share/plasma/plasmoids/net.lemche.colormode/contents/code/color-mode`.

| Argument | Effect |
| :-- | :-- |
| `light`, `dark` | Switch to that mode |
| `toggle` | Switch to the other mode |
| `state` | Print `light` or `dark`, change nothing |

## Which themes it uses

- **Global theme:** the light and dark themes chosen in System Settings, the same two that Quick
  Settings shows. If none is chosen, Breeze and Breeze Dark.
- **GTK theme:** the one with the same name as the global theme, if it is installed. Otherwise Breeze,
  which takes its colours from the KDE colour scheme.

A switch by hand turns off Plasma's automatic day/night switching, if it was on. That is how
`plasma-apply-lookandfeel` works.

## Status

| What | How | Result |
| :-- | :-- | :-- |
| The switch script | `make test`: against stand-ins for the KDE tools | Passes |
| A click on the widget | 20 December 2026, Plasma 6.6.7 on Kubuntu 26.04, Wayland: simulated clicks in `plasmawindowed`, to light and back, before the code moved to this repository | An open Electron 44 window and an open GTK 3 window followed both |
| The code in this repository | 26 December 2026, Kubuntu 26.04: `make install`, then the script to dark and back to light on a live desktop | Global theme, GTK theme and light/dark preference changed each way |
| The `.deb` | Every pull request: built, installed and purged on an Ubuntu runner without Plasma | Files and command are in place, and gone after the purge |
| The `.deb` on a Plasma desktop | | **Untested** |
| Keyboard shortcut, GTK 4 apps, Flatpak apps, other Plasma versions, X11 | | **Untested** |

## Licence

[MIT](LICENSE)
