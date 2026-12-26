# Hyprland Lua

## Purpose

Keep Hyprland behavior editable without rebuilding Home Manager.

## Ownership

- `hyprland.lua` owns display, input, layout, visuals, rules, shortcuts, and Noctalia startup and commands.
- `.luarc.json` uses the `hl` definitions exposed by NixOS at `/run/current-system/sw/share/hypr/stubs` when Hyprland is enabled. On other systems, accept the LuaLS warning rather than installing separate stubs or suppressing diagnostics.
- `../../modules/homeModules/hyprland-module.nix` owns the directory link and generated session loader. Do not duplicate its systemd hooks here.

## Local Contracts

- Use the Lua API of the shared Nixpkgs Hyprland. Load Noctalia on `hyprland.start`, not on configuration reload.
- Enable natural touchpad scrolling to match Niri.
- `Mod+H/L` cycles backward/forward within the workspace; `Mod+Tab` cycles forward. Directional window and monitor shortcuts use `H/L` only; leave `J/K` unbound.
- `Mod+N` toggles the note scratchpad. When created empty, it opens `$EDITOR` in Kitty in `~/Notes`. Moving a window there must not launch another editor.

## Work Guidance

- Mirror supported Niri navigation from `../../modules/homeModules/niri-module.nix` while preserving Hyprland-specific shortcuts. Keep command dependencies in the Home Manager profile.

## Verification

- From the checkout root, run `Hyprland --verify-config -c "$PWD/config/hyprland/hyprland.lua"`. After activation, check both `Hyprland --verify-config` and `Hyprland --verify-config -c ~/.config/hypr/hyprland.lua`. The latter resolves the loader into the Nix store. If the live file is missing, verify `readlink -e ~/.config/hypr/live/hyprland.lua` points into `~/Nix/config/hyprland`.
- In a running Hyprland session, run `hyprctl deprecated-config` after reload. Expect `all good!`; `--verify-config` alone does not report deprecated settings.
- On a Hyprland system with LuaLS installed, run `lua-language-server --check="$PWD" --checklevel=Warning` from this directory.

## Child DOX Index
