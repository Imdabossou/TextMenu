# Building Text Menu

The widget is plain QML, so there is nothing to compile.

- **Pack it:** `./build.sh` writes `TextMenu-<version>.plasmoid`. Needs Python 3.
- **Install it:** `kpackagetool6 -t Plasma/Applet -i TextMenu-<version>.plasmoid`
- **Update it:** use `-u` instead of `-i`, then log out and back in.
- **Remove it:** `kpackagetool6 -t Plasma/Applet -r org.textmenu.plasma`

At run time it uses `kstart` and `kioclient` (kde-cli-tools) and `dbus-send` (dbus).

## Layout

- `package/metadata.json`: name, version and id
- `package/contents/ui/main.qml`: the button and its menu
- `package/contents/ui/configMenu.qml`: the settings page
- `package/contents/config/`: the stored settings

## Tests

`tests/test.sh <steps>` starts a private Plasma on a virtual screen, clicks through `tests/<steps>.sh` and prints `ok` or `FAIL` for each check. Screenshots and logs go to `tests/out-<steps>/`.

| Steps | Covers |
| --- | --- |
| `steps` | Adding, renaming and launching entries |
| `steps-folder` | Add Folder |
| `steps-icon` | Icon instead of text |
| `steps-system` | System Settings, Restart, Power Off and Log Out prompts |
| `steps-review` | Programs in subfolders, incomplete entries, keyboard use and broken settings |
| `steps-names` | Blank, long and HTML-like names, icons from a file, damaged entries |
| `steps-long` | A menu of 40 entries, and keeping the place in the settings list |
| `steps-restart` | Settings after Plasma restarts |
| `steps-autohide` | An auto-hiding panel |
| `steps-lock` | Lock Screen and Sleep |
| `steps-vertical` | A vertical panel (screenshots only) |
| `shots-light`, `shots-dark` | Pictures for the README |

Needs KWin, plasmashell, XWayland, xdotool, Spectacle, ImageMagick, Konsole, Dolphin and Kate.
