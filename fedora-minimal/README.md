# Minimal Desktop

A sober, keyboard-driven Hyprland desktop for Ubuntu 26.04 and later and for Debian 13, installed next to GNOME. Existing open source tools do the work wherever possible; this repository installs, configures and secures them.

| Need | Tool |
|---|---|
| Windows, workspaces, gestures | [Hyprland](https://hypr.land) |
| Bar, dock, search, window overview, control center, notifications, lock screen | [DMS (Dux Modular Shell)](https://github.com/duxlabs-dev/dux-shell), MIT |
| Simple fallback if DMS is missing or stops | Waybar, Wofi, Mako, Hyprlock |

**Not yet validated in a real graphical session.** Try it in a VM first, with 3D acceleration enabled.

# ⚠️ DEBIAN 13: THIS ENABLES BACKPORTS AND UPGRADES YOUR GRAPHICS DRIVERS

> [!WARNING]
> **Hyprland is not in Debian 13 itself, only in `trixie-backports`.** `./install.sh` enables this official Debian repository automatically if it is missing.
>
> **This also upgrades Mesa, the graphics drivers, for the whole system, GNOME included** (25.0 to 26.1 when tested in December 2026). `./rollback.sh` and `./uninstall.sh` do not undo it.

It applies to `--fallback` too; only `--config-only` installs no package. Ubuntu is not affected.

## Install

From GNOME, as your normal user:

```
./install.sh
```

Then log out and select Hyprland on the login screen.

- Ubuntu: the `universe` repository must be enabled (the Ubuntu Desktop default).
- Debian: your user must be allowed to use `sudo`. If you set a root password when installing Debian, it is not: as root, run `apt install sudo && /usr/sbin/adduser YOUR_USER sudo`, then log out and back in.
- The default mode adds two repositories published by the DMS authors, as given in the [official instructions](https://duxlabs.dev/docs/dms/installation): `ppa:duxlabs/dux-repo` and `ppa:duxlabs/dms` on Ubuntu, `home:duxlabs-dev:dux-repo` and `home:duxlabs-dev:dms` from the openSUSE Build Service on Debian. As with any third-party repository, its owners can ship updates to your system.
- It also installs two community DMS plugins for the launcher, pinned to a tested commit: [Calculator](https://github.com/rochacbruno/DankCalculator) and [Web Search](https://github.com/devnullvoid/dms-web-search).
- `./install.sh --fallback` adds no third-party repository and uses Waybar/Wofi.
- `./install.sh --config-only` only redeploys the configuration.

The installer refuses live sessions and unsupported releases, warns when 3D acceleration is missing, and restores the previous configuration if Hyprland rejects the new one.

## Shortcuts

`Super` is the Windows key, or Cmd on a Mac keyboard.

| Keys | Action |
|---|---|
| Super Enter / Space / Tab | Terminal / search / window overview |
| Super E / Q / F | Files / close window / fullscreen |
| Super C / N / Escape | Control center / notifications / power menu |
| Super L, Super Shift S | Lock, screenshot to clipboard |
| Super Shift Escape | Leave Hyprland |
| Alt H J K L | Focus left, down, up, right |
| Alt Shift H J K L | Move the window (into a group if there is one) |
| Alt 1–9, Alt Shift 1–9 | Go to workspace, send window to workspace |
| Alt and the key above Tab | Previous workspace |
| Alt - / =, with Shift for height | Shrink / grow |
| Alt / | Switch between horizontal and vertical split |
| Alt , | Group windows as tabs (accordion) |
| Alt Shift Space | Float or tile |
| Alt Shift Tab | Send the workspace to the next monitor |
| Alt Ctrl H / L | Send the window to the left / right monitor |
| 3-finger horizontal swipe | Change workspace |

Symbols and digits name US key positions. They are physical keys, so on AZERTY use the digit row without Shift, `)` and `=` to resize, `!` for `/` and `;` for `,`.

## Customize

- Shortcuts, keyboard layout, monitors, apps per workspace: `~/.config/fedora-minimal/user.conf` on Ubuntu 26.04, `user.lua` in the same folder on 26.10 and Debian 13. Both contain examples.
- Appearance, bar, dock, wallpaper: the DMS settings window, opened from the control center.

Neither is overwritten by a reinstall or a rollback. The keyboard layout defaults to French.

**VM on a Mac:** if macOS keeps the Cmd shortcuts, set `$mod = ALT` in `user.conf` (`mod = 'ALT'` in `user.lua`).

## Recovery

Log into GNOME, or press Ctrl+Alt+F3, then run `./rollback.sh`. It restores the previous configuration; repeat it to go further back. `./uninstall.sh` does the same. Packages, repositories and your personal settings stay. To remove the repositories on Ubuntu, run `add-apt-repository --remove ppa:duxlabs/dms` as administrator, and the same for `ppa:duxlabs/dux-repo`. On Debian, delete `duxlabs-*.list` and `fedora-minimal-backports.sources` from `/etc/apt/sources.list.d/`, and `duxlabs-*.asc` from `/etc/apt/keyrings/`. Backups live in `~/.local/state/fedora-minimal/`.

`./diagnose.sh` gathers versions, missing programs and the last logs. Read its output before sharing it.

## Tests

`./tests/check.sh` checks syntax, deployment and rollback without touching your configuration. `./tests/install-debian.sh` runs the real installer in a disposable Debian 13 container; the command is at the top of the file.
