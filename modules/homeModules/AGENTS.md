# Home Manager feature modules

## Purpose

Define reusable user-level applications, desktop behavior, themes, shells, and toolchains exposed through `flake.homeModules`.

## Ownership

- Each top-level Nix file owns one named Home Manager feature.
- `browsers-module.nix` provides Firefox and Google Chrome for `oung` and `chan`. Enable Firefox through `programs.firefox` without duplicating it in `home.packages`.
- `communication-module.nix` owns team and company communication clients.
- `cli-utils-module.nix` owns shared CLI utilities, including the `tdf` terminal PDF viewer, and Atuin's command-recording filters. It installs and selects the nixpkgs Kanagawa dark flavor for Yazi.
- `file-share-module.nix` provides rsync, lazyrsync, and the OpenSSH client for local and SSH transfers. It installs SSHFS and the nixpkgs Yazi SSHFS plugin for the `oung` profile. Press `M` then `s` in Yazi to mount or unmount a remote directory. The NixOS configuration owns the SSH service and firewall.
- Under the SSHFS plugin's `~/mnt` directory, Yazi identifies common image formats by filename extension and loads previews when highlighted.
- `git-module.nix` owns shared Git settings and GitHub CLI. Set `programs.git.settings.user` in each profile, never in the shared module. On x86-64 Linux it also installs DiffBandit (`diffbandit` or `git diffbandit`) without replacing the Git pager.
- `helix-module.nix` configures `hx` with bundled Kanagawa and Tree-sitter, inline diagnostics, and no format on save. Use a block cursor in normal mode and a vertical bar in insert mode. `Space q` in normal mode runs `:quit` without discarding unsaved edits. Keep `EDITOR=nvim`. Reuse servers from `neovimTools` and the enabled development environments; scope additional servers to Helix through `programs.helix.extraPackages`.
- Helix uses `tsrs --lsp -stdio` from the user’s npm global `PATH` alongside Oxlint for JS/TS, JSX, and TSX. Keep external code and Svelte workspace trust off. Disable the built-in Lua and Python server lists in Helix only.
- `neovim-tools-module.nix` provides Neovim, `EDITOR=nvim`, ripgrep, Tree-sitter, language servers, formatters, and linters for `chan` and `oung`. It leaves Neovim configuration and plugin selection to the user.
- `neovim-module.nix` imports `neovimTools` for `oung` and clones `https://github.com/oungseik/neovim-config` into `${xdg.configHome}/nvim` during activation only when the path is absent. The checkout stays writable and updates are manual; existing paths are never overwritten or pulled, and paths without Git metadata produce a warning. Initial cloning requires network access; failure stops activation.
- Keep Markdown Oxide out of `neovimTools` and leave Helix’s Markdown language-server list empty. Verify nested relative links before re-enabling it.
- `neovim-module.nix` installs Neovide from shared nixpkgs through `programs.neovide` and generates `~/.config/neovide/config.toml` with the bundled ZedBrains Mono font at 14 pt and JetBrains Mono as fallback.
- Neovide uses native box drawing with thin and thick stroke sizes of 2 and 3.
- `password-managers-module.nix` owns `pass`, GnuPG, and terminal pinentry for `oung` and `khinlapyaewon`. The GPG agent caches each key's passphrase for 30 minutes from unlock. On Linux the module also installs the `pass` extensions and supplies the Television channel for copying passwords and OTP codes.
- `desktop-module.nix` owns user tools and services shared across compositors, including `ddcutil`, `wl-clipboard`, and the fallback GNOME Polkit agent; `noctalia-module.nix` disables that agent when Noctalia is composed.
- `e-reader-module.nix` owns the document readers Evince and Zathura and installs the local ZedBrains Mono package for the girara UI font; Zathura carries the Kanagawa Lotus light palette inline (values from rebelot/kanagawa.nvim), rerenders pages as lotus paper with image hues kept, and renders UI text in the configured ZedBrains Mono size.
- `shell-scripts-module.nix` owns `qr-scan`, its runtime dependencies, and the QR Scan desktop entry.
- `gui-dev-tools.nix` installs the local Claude Desktop package, the pinned upstream Codex Desktop package, the pinned `packages.opencode-desktop` AppImage, and Zed with declarative vim mode and mutable user settings. VS Code and Cursor stay commented out.
- `gaming-module.nix` installs PCSX2 and Bottles from the shared nixpkgs pin. Open Bottles from Noctalia to install and launch Windows games graphically. The Bottles package includes UMU for Proton games.
- `hyprland-module.nix` links `~/.config/hypr/live` to `~/nix/config/hyprland`. Home Manager generates the Lua entry point with systemd hooks. Require the live file by its absolute XDG path so lookup never depends on the loader's Nix store location. NixOS supplies the compositor and portal; keep both Home Manager package options null.
- `music-module.nix` owns MPD, mpd-mpris, rmpc, and the `music` shell application.
- `niri-module.nix` owns declarative Niri settings, generated KDL validation, keybindings, window rules, layout, and GNOME/GTK/GNOME Keyring portal routing.
- `theme.nix` owns shared GTK/Qt styling, per-user fontconfig, and the 24px Bibata Modern Ice pointer default; it installs Roboto and the Noto Sans Thai/Myanmar subsets, keeps Roboto as the primary sans-serif with Thai/Myanmar fallback, supplies Myanmar fallback for explicit Roboto requests (including Zed UI), and supplies Thai/Myanmar fallback for ZedBrainsMono requests. Qt 5/6 general fonts inherit GTK's font family and size.
- `ssh-module.nix` owns `homeModules.ssh`, the `config.local` include, and `sshDevHosts.<name>` expansion. Each profile supplies the user, identity, Cloudflare and LAN hostnames, development alias and ports. Require literal aliases and reject case-insensitive collisions across all generated names, including `-lan`. Plain and development aliases use Cloudflare; `-lan` variants bypass the proxy. Share the strict host-key pin and identity across all four. Only development aliases set loopback forwards.
- `ssh-ports-module.nix` packages `ssh-ports` with `writeShellApplication`. Use `/usr/bin/ssh` on Darwin for Keychain support and `pkgs.openssh` elsewhere. Generate standalone shortcuts from `sshPortShortcuts.<command> = "destination"` rather than Zsh aliases. Only use the profile's optional `SSH_PORTS_DEFAULT_HOST` for a leading port or port pair. Validate `PORT` or `LOCAL:REMOTE` in 1–65535 before connecting. Bind `127.0.0.1` locally, target remote `localhost`, and exit on bind failure. Keep each invocation in the foreground on its own connection for Ctrl+C. Keep host names, route selection and private configuration out of this module.
- `terminal-module.nix` owns Kitty and Ghostty settings and installs the local ZedBrains Mono package. Kitty maps the Thai and Myanmar (including Extended-A/B) Unicode blocks to their Noto Sans families without a cell-height override and keeps programming ligatures enabled. Ghostty uses Kanagawa Wave, 14pt ZedBrains Mono, 90% background opacity, a non-blinking cursor, and a discrete mouse-wheel multiplier of `1`; it unbinds `Ctrl+Shift+H/L/X/Z/G` for terminal applications.
- `television-module.nix` selects the precompiled `packages.television` for `oung` through `programs.television.package`. Keep shell history and search with Atuin.
- `television-module.nix` also owns `tv access` for `oung` on `suvannabhumi` only. Offer Open All, Stop All, and independent Avahi and Cloudflare toggles. Preview status without privileges and warn when SSH is off. Use an `execute` action with normal `sudo`; confirm before starting SSH or disconnecting an active tunnel regardless of shell environment. On startup failure stop only newly started services, including SSH and pending tunnel retries. Keep unit lifecycle in the host module.
- `tmux-module.nix` owns Tmux configuration and installs the local Airmux session manager package.
- `developmentEnvironments/` is delegated to its child DOX.
- Enablement and ordering remain owned by the profiles under `../home/`.

## Local Contracts

- A feature module must export a unique `flake.homeModules.<name>` value and must not enable itself in a profile.
- Features must work through standalone `flake.homeConfigurations` profiles and must not depend on Home Manager being embedded into NixOS.
- `gui-dev-tools.nix` installs `inputs.codex-desktop-linux.packages.<system>.default` directly, without a local package wrapper or third-party Home Manager module. Use shared Nixpkgs for its runtime libraries; update the app separately with `just tack update codex-desktop-linux`. Launch it with `codex-desktop` or the ChatGPT Community desktop entry. Do not set `CODEX_CLI_PATH`; its bundled backend remains independent of any separately installed terminal CLI.
- `homeModules.desktop` must remain compositor-independent and compose with the shared `nixosModules.desktop` system base.
- `homeModules.desktop` installs `ddcutil` for DDC/CI external-monitor control independently of the desktop shell; `nixosModules.desktop` supplies I²C device access.
- `homeModules.desktop` installs the Superfile terminal file manager and configures udiskie to automount removable media with its tray icon disabled. Keep login startup for `chan`. The mounted-device notification’s **Browse directory** action opens Thunar directly, independent of the default folder handler.
- `desktop-module.nix` also exports `homeModules.udiskieOnDemand` for `oung`. It keeps the shared settings, puts `udiskie` on `PATH`, and removes login startup. Run `udiskie` in the foreground and stop it with Ctrl+C.
- `homeModules.desktop` sets Thunar thumbnails to **Local Files Only** via Xfconf at each activation. Individual profiles can override this default.
- Keep compositor modules strictly compositor-specific and composable with the shared desktop modules.
- Keep binaries invoked by generated configuration or keybindings available from the same profile.
- Profiles compose `homeModules.terminals` and enable the chosen terminal through its Home Manager `programs.<name>.enable` option. `oung` and `chan` use Kitty; Niri and Hyprland open it with `Mod+Return` and `Mod+T`. The macOS `khinlapyaewon` profile uses Ghostty.
- `gaming-module.nix` backports the Clang 23 fixes for GNUstep Base required by Bottles through `patool` and `unar`. Remove the overlay once shared nixpkgs includes [#607236](https://github.com/NixOS/nixpkgs/pull/607236).
- Profiles can opt into Lutris with `programs.lutris.enable = true`. The gaming module supplies stable WoW64 Wine as its default runner and Winetricks in its runtime. Lutris manages installed games, Wine prefixes, and per-game settings.
- Zsh reapplies every merged `home.sessionPath` entry for interactive shells when a graphical session carries stale Home Manager source guards.
- Interactive Zsh sources `~/.config/zsh/local.zsh` at startup when readable; keep local secrets and installer-managed exports there, outside the Nix store.
- All profiles use Zoxide for `cd` in Zsh and alias `z` to `cd`.
- Use Starship's default directory scan timeout in `cli-utils-module.nix`. Setting `scan_timeout = 0` triggers prompt warnings on Starship 1.28.
- Keep Atuin history slim by excluding simple navigation/listing, screen/session noise, bare editor/UI launches, and bare Git inspections. Preserve argument-bearing editor/UI calls, compound commands, Git mutations, and rare meaningful commands; frequency alone is not an exclusion criterion.
- Atuin filters match whole commands, never arbitrary command-name prefixes. Filter changes affect future recordings; pruning existing history requires explicit approval.
- Tmux sets `default-terminal` to `tmux-256color` for all profiles.
- With Kitty enabled, Tmux uses width 2 for regional indicators (`U+1F1E6–U+1F1FF`) so incremental flag redraws do not shift the rest of the row.
- Tmux resolves `default-shell` from the current user's passwd entry and clears tmux-sensible's `default-command` after plugin loading so dev shells cannot replace it through `$SHELL`.
- Tmux snapshots are per server: `tmux-resurrect` writes under `~/.local/state/tmux/resurrect/<socket>` and restores all pane processes with `@resurrect-processes ':all:'`; pane contents are not captured.
- Tmux save and restore stay manual on the plugin's `prefix C-s` / `prefix C-r` bindings, and snapshot retention deliberately stays at the plugin default (age-based cleanup, never below five files).
- Tmux owns pane navigation and keeps 50,000 lines of history; preserve Kitty's disabled `Ctrl+Shift+H/L/X/Z/G` bindings for the Tmux/Vim workflow.
- Tmux marks the active window by color, without underlining its name.
- Kitty leaves window sizing to the compositor. Set `remember_window_size = false` so new windows do not restore a maximized state. Keep 10,000 scrollback lines, the default repaint delay, and remote control disabled.
- Frequently changed application configuration belongs under `config/<program>` and is linked by its module with `config.lib.file.mkOutOfStoreSymlink` so edits do not require a Home Manager rebuild.
- Stable application configuration remains declarative in its module. Edit Hyprland behavior under [`config/hyprland`](../../config/hyprland/AGENTS.md), not in the generated entry point.
- Niri's `wayland.windowManager.niri.settings.binds` is the default source of truth for window, workspace, and monitor navigation; Hyprland mirrors supported semantic equivalents except for the Hyprland-specific bindings documented in `config/hyprland/AGENTS.md`.
- Home Manager generates and build-validates Niri's `config.kdl`; do not also link or hand-maintain that path.
- Niri focuses a window on hover only when doing so keeps the view stationary.
- Niri anchors the laptop panel (`eDP-1`) at (0, 0) so the adapter (`DP-1`) and built-in HDMI port (`HDMI-A-1`) both extend the desktop to the right.
- Niri screenshots save to `~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png`; keep this aligned with Noctalia's UI-managed output policy in `../../config/noctalia/AGENTS.md`.
- `shellScripts` supplies launcher dependencies through each `writeShellApplication`; do not add those dependencies to `desktop-module.nix` solely for a launcher.
- Niri's `Mod+N` runs `neovide` directly on the focused workspace without setting a working directory.
- Keep MPD and mpd-mpris off at login, without socket activation. Order and bind mpd-mpris to MPD. `music start` and `music stop` control both user units together. Run `rmpc` manually in a terminal; keep music out of Niri bindings and Television.
- Niri spawns Discord and Slack at startup; its window rule opens every new window with app-id `discord` or `slack` on the `communication` workspace, including later launches.
- Niri opens Google Chrome windows on the `browser` workspace by app-id `google-chrome` or `google-chrome-stable`; Playwright drives Chrome for Testing, which reports app-id `chromium-browser` and is intentionally left on the focused workspace.
- Run `qr-scan` from the shell or choose **QR Scan** in the launcher to select a screen region with `slurp`. The script pipes a `grim` capture into `zbarimg`, prints decoded codes to stdout, and copies them to the clipboard. If decoding fails, it exits nonzero and preserves the clipboard.
- Niri's `Mod+Shift+Insert` opens Television's `pass` channel in a dedicated Kitty window floating at 60% width and 80% height. This window uses `close_on_child_death=yes` so clipboard background processes cannot hold it open after the copy action exits; retain the channel's `execute` actions and one-second clipboard delay.
- `Mod+Ctrl+Shift+H/L` moves the current workspace between horizontal monitors; `Mod+Alt+H/L` moves the focused window.
- Keep the GNOME portal in the Home Manager portal set so Niri screen sharing remains available when Hyprland is composed in the same profile.
- Hide Google Meet's screen-sharing status popup in both Niri and Hyprland while retaining a 3px compositor indicator.
- Hyprland starts XDG autostart applications through its Home Manager systemd integration so login services such as GNOME Keyring complete startup.
- Modules that expose mutable configuration still manage their packages, out-of-store links, and stable integration settings; their mutable content is owned by `config/`.
- `noctalia-module.nix` installs `pkgs.noctalia` v5. Derive both out-of-store links from `${config.home.homeDirectory}/nix/config/noctalia/${config.home.username}`: link the directory as `xdg.configFile.noctalia` and its `state/settings.toml` as `xdg.stateFile."noctalia/settings.toml"`. Do not copy settings on activation or fall back to another user. Adopt existing state files with Home Manager's `-b` backup option rather than forcing replacement.
- Leave `~/Pictures/Wallpapers` user-managed. Noctalia reads wallpapers directly from the checkout as specified in [`config/noctalia/AGENTS.md`](../../config/noctalia/AGENTS.md).
- Noctalia owns native locking and clipboard persistence; do not install Hyprlock, Hypridle, or `wl-clip-persist`. Do not enable automatic idle locking. `Mod+Shift+Delete` locks manually with `noctalia msg session lock`. Keep Noctalia's existing lock-before-suspend behavior.
- Noctalia owns Polkit authentication prompts: keep `shell.polkit_agent` enabled through its UI and `services.polkit-gnome.enable = false` in `noctalia-module.nix`. Keep the system's `security.polkit.enable` enabled.
- Niri and Hyprland use native Noctalia startup, launcher, audio, brightness, screenshot, and lock commands. Niri also uses native monitor-power commands; its `Alt+Print` retains the window screenshot. Re-enter the graphical session after activating the migration so the old shell and idle services are no longer running.

## Work Guidance

- Extend an existing feature when ownership is clear; add a new module only for an independently selectable feature.
- Group Niri bindings by purpose inside `settings.binds` and keep hotkey-overlay titles concise.
- In Niri, `Mod+Tab` cycles right through columns on the current workspace and wraps to the first, independently of focus history. Stacked/tabbed windows use `Mod+J/K`; floating and tiled layouts use `Mod+Shift+V` to switch focus.
- Both compositors use `Mod+Shift+Tab` to toggle the current and previous workspace.
- Put a desktop tool in `homeModules.desktop` only when it is compositor-independent and intended across desktop profiles.
- Add each new compositor as its own feature and reuse the shared desktop module instead of copying common tools.
- Keep packages, session variables, and stable configuration together when they form one feature; split out only configuration that changes frequently.
- Keep database servers project-specific.

## Verification

- For `ssh-module.nix`, evaluate two `sshDevHosts` together and check each alias with `ssh -G` for the intended hostname, proxy, host-key pin, user, identity and forwards. Confirm a generated alias collision fails evaluation.
- Build the `ssh-ports` applications and run them outside Zsh. Check an explicit destination with no default, then both Mac shortcuts. Use `ssh -G` to verify routing and `4000 5001:5000` mappings. Verify malformed first mappings fail before connecting, IPv6 destinations still work, a busy IPv4 port fails the entire command, and Ctrl+C frees only that invocation’s ports.
- Run `just check oung` and `just check chan`.
- For music changes, check `systemctl --user is-active mpd mpd-mpris` reports both inactive after login and after `music stop`. After `music start`, verify both units are active and `rmpc queue` returns the MPD queue.
- Check `hx --health nix` and `hx --health typescript`. Verify TypeScript hover and Oxlint warnings. Run `tsrs --noEmit` in the project for type checking; Helix 25.07.1 cannot pull file diagnostics from `tsrs`.
- Build both Linux activation packages after Noctalia integration changes. Check each generation’s Noctalia config and state links target its own username, verify native IPC bindings and check for retired shell, locker, and idle services.

## Child DOX Index

- [`developmentEnvironments/AGENTS.md`](developmentEnvironments/AGENTS.md) — language toolchains, debugger assets, mutable user toolchain state, and deferred environments.
