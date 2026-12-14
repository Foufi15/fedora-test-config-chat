# Fedora Minimal — V2 alpha

Original minimal desktop concept for Fedora Workstation, with Hyprland and a small QML shell. Not a macOS clone. **Experimental, not validated in a Fedora graphical session.**

## Install

From GNOME, as your ordinary user, run `./install.sh`. Requires Fedora Workstation (not Atomic), working repositories and sudo. Hyprland 0.48–0.57 are targeted, not certified. Versions 0.55+ use an experimental Lua configuration. The installer does not enable COPR automatically; if required packages are unavailable, it stops, leaving GNOME untouched. Quickshell is optional; if it is absent or exits, Waybar/Wofi are used. `./install.sh --fallback` deliberately selects that mode. `./install.sh --config-only` skips package installation. Log out and select Hyprland in GDM. Test in a VM first, with 3D acceleration if available.

## Included

- Monochrome top bar, workspace navigation, auto-hide text dock, application search, workspace chooser, control panel (real commands for audio/brightness, external network and Bluetooth dialogs), shell light/dark toggle, notifications via Mako, screen lock and idle lock.
- Ghostty when available, Kitty otherwise; tmux, optional Yazi. French keyboard default: change `kb_layout` before login if needed.
- Alt H/J/K/L focus, Alt Shift H/J/K/L move; Alt 1–9 workspaces; Alt Shift 1–9 move; Super Enter terminal, Super Space search, Super Tab overview, Super Q close, Super F fullscreen, Super E files, Super L lock, Super Shift S screenshot to clipboard, Super Shift Escape exit.

## Limitations

QML uses Quickshell 0.3 APIs; no runtime validation performed. Overview is a workspace selector, not live window thumbnails. Dock uses text labels, no global application menus. Theme toggle applies to shell only, not all GTK/Qt apps. Popup placement depends on compositor. Waybar fallback does not offer the full shell. Lua dispatch compatibility must be validated on the target version. No custom wallpaper, no screen dimming or automatic suspend policy. Package install time varies. No automatic third-party repositories or drivers. Hardware-dependent controls can fail. The shell's dock and popups need real-session testing.

## Recovery

Log into GNOME or use Ctrl+Alt+F3. Run `./rollback.sh` from the repository to restore the most recent configuration snapshot, including symlinks. `./uninstall.sh` is an alias for one rollback; repeat to unwind earlier installs. Packages remain installed. `./update.sh` reapplies the current checkout (it does not fetch remote changes). Backups live in `~/.local/state/fedora-minimal/`. Save any new modifications before rollback. Installer replaces managed config directories after backing them up. Do not run installation/rollback concurrently or in an active Hyprland session.

## Diagnostics

`hyprctl configerrors`, `hyprctl version`, `journalctl --user -b`, and `${XDG_RUNTIME_DIR}/fedora-minimal-shell.log`. Run `qs -c fedora-minimal` manually to troubleshoot. Test `./tests/check.sh` before deployment. Review official docs at https://wiki.hypr.land/ and https://quickshell.org/docs/.

## V2.1 recovery release
`./install.sh` now defaults to Waybar/Wofi for reliability. Optional packages no longer abort installation; `./install.sh --quickshell` opts into the experimental shell. Installation logs are saved in the state directory. Run `./diagnose.sh` if installation or login fails. Review output before sharing. The Lua and graphical paths still require a real Fedora session for validation.

## Ubuntu
`./install.sh` also supports Ubuntu 26.04 or later, with the `universe` repository enabled (the Ubuntu Desktop default). Earlier releases are refused: 24.04 has no Hyprland package and 25.10 ships 0.41, below the 0.48 minimum. `--quickshell` needs Ubuntu 26.10; on 26.04 the package is missing and Waybar/Wofi are used. Yazi is not packaged for Ubuntu and is skipped.
