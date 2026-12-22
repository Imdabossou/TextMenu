# AGENTS.md

KDE Plasma 6 panel widget in plain QML. Id `org.textmenu.plasma`.

## Commands

- Pack: `./build.sh`
- Test: `tests/test.sh steps` (see [BUILDING.md](BUILDING.md) for the others)

## Conventions

- Branches: work on `development`; `main` only gets tested changes.
- Never change the widget id. Plasma uses it to find people's saved menus.
- Colours and sizes come from Kirigami and the Plasma theme. No fixed colours.
- Settings must keep loading menus saved by older versions. `items` is a JSON list of `{name, icon, type, target}`, where `type` is `app`, `folder` or `command`.
- Keep README.md short. Build and technical detail goes in BUILDING.md.

## Traps

- A program started through the `executable` engine is killed when it logs something after the launcher has exited, because the pipe is closed. Send its output to `/dev/null`.
- `dbus-send` needs `--print-reply`. Without it the sender leaves before the service has started, and the request is dropped.
- The menu's `ScrollView` may only contain its `ListView`. Anything else in it, even a `FontMetrics`, leaves the menu blank.
- The tests block the system bus so that a power option can't reach the real computer. Keep it that way.
