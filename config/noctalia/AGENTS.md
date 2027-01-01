# Noctalia v5

## Purpose

Keep each Linux user's Noctalia preferences writable through the UI and independent of other users.

## Ownership

- `oung/` and `chan/` each contain one username's configuration and plugins. The shared [Home Manager module](../../modules/homeModules/noctalia-module.nix) selects the directory and owns both links.
- `<username>/state/settings.toml` mirrors `~/.local/state/noctalia/settings.toml`. Keep it below `state/` so it is not also loaded as base configuration. Leave other runtime state and caches outside Git.

## Local Contracts

- Change only the requested user's files. Never sync settings between users on activation or commit a shared `state/` path. UI saves and startup migrations write through the state link without a rebuild.
- Use the UI and retain its generated settings. Edit TOML directly only on explicit request. If the UI is unavailable, report the required steps instead.
- Manage plugins only through Noctalia's UI and registry. Do not patch registry snapshots.
- Use literal `~/` paths and check for absolute paths after file selection. Point the wallpaper picker, light/dark directories and default, last and per-monitor images at `~/nix/assets/wallpapers/`. Track new images with the requesting user's settings.

## Work Guidance

- Preserve each user's bar, fonts, theme, wallpaper and clipboard preferences during integration changes. Do not apply `oung`'s layout to `chan`.
- For `oung`, keep the Taskbar grouped by workspace with one icon per open window. Show privacy indicators only during capture and at most three notification toasts on the focused monitor.
- For `oung`, align screenshots with Niri: enable Save to File, set Save Folder to `~/Pictures/Screenshots` and Filename Pattern to `Screenshot from %Y-%m-%d %H-%M-%S` without the `.png` extension.
- Do not enable automatic idle actions. Keep the native Polkit agent enabled in Settings → Security → Polkit Agent; Home Manager disables the external GNOME agent.

## Verification

- From the checkout, run `noctalia config validate config/noctalia/<username>/state/settings.toml` for each changed mirror. After switching, `noctalia config validate` checks the active merged configuration.

## Child DOX Index

None.
