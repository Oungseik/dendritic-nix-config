# dendritic-nix-config

Personal Nix flake for the `hongsawatoi`, `suvannabhumi`, and `ramannadesa`
NixOS hosts. Home Manager profiles for `oung`, `chan`, and `khinlapyaewon`
are standalone.

## Apply

For `oung`, switch NixOS first, then Home Manager:

```sh
sudo nixos-rebuild switch --flake .#hongsawatoi
home-manager switch --flake .#oung
```

On `khinlapyaewon`'s MacBook Neo, install Nix with flakes enabled and run the
following from the repository. In a Git checkout, Nix includes only tracked files.

```sh
nix run .#homeConfigurations.khinlapyaewon.config.programs.home-manager.package -- switch --flake .#khinlapyaewon
```

The new profile assumes the macOS account is `khinlapyaewon` with home directory
`/Users/khinlapyaewon`; adjust both in `modules/home/khinlapyaewon.nix` if needed.
The profile includes Ghostty, Tmux, Neovim, Bun, Starship, the shared CLI tools,
and Zsh configuration. Ghostty appears in `~/Applications/Home Manager Apps`.
If the account already uses Home Manager, keep its original `home.stateVersion`.

Home Manager manages `~/.zshenv`, `~/.zprofile`, `~/.zshrc`,
`~/.config/tmux/tmux.conf`, and `~/.config/ghostty/config`. If it reports
conflicts on the first switch, move the existing files aside. Put interactive
Zsh settings to keep in `~/.config/zsh/local.zsh`. On macOS, Ghostty also loads
files in `~/Library/Application Support/com.mitchellh.ghostty` after the
Home Manager configuration, so existing settings there can override it.

### Installing `suvannabhumi`

The host module includes the machine's generated hardware configuration. [Host module](modules/hosts/suvannabhumi.nix)

1. Declare the intended user's account in the host module and confirm that `system.stateVersion` matches the first installation release. For remote login, add an SSH firewall rule scoped to the trusted network interface.
2. Run `just check-nixos`. With the configured root and boot partitions mounted at `/mnt` and `/mnt/boot`, install with `sudo nixos-install --flake .#suvannabhumi`.
3. After boot, apply system changes with `sudo nixos-rebuild switch --flake .#suvannabhumi`. If the chosen user is `oung`, run `home-manager switch --flake .#oung`. For another user, configure a Home Manager profile for their Linux account.

### Installing `ramannadesa` (ASUS VivoBook)

`ramannadesa` comes from Rāmaññadesa, “land of the Mon.” `chan@ramannadesa`
uses SDDM, Hyprland, and Noctalia v5. The [host](modules/hosts/ramannadesa.nix)
includes the VivoBook’s generated hardware configuration. Both Linux users
share the same Noctalia settings via `~/Nix/config/noctalia/state/settings.toml`.
Keep the checkout at `~/Nix` for each user. UI edits write to that checkout;
share updates through Git.

1. For a fresh installation, verify the ext4 root, VFAT boot, and swap UUIDs
   against `lsblk -f` on the VivoBook. If the disk layout changed, regenerate
   the hardware configuration and update the inline host attributes. Preserve
   the original state versions for an existing system and home.
2. With root mounted at `/mnt` and boot at `/mnt/boot`, run `just check-nixos`
   and `just check chan` from the flake checkout.
   Install with `sudo nixos-install --flake .#ramannadesa`, then set the local
   password with `sudo nixos-enter --root /mnt -c 'passwd chan'` before rebooting.
3. After boot, log in as `chan` on a TTY and run `home-manager switch --flake .#chan`
   from the checkout before starting Hyprland in SDDM. `Super+Return` opens
   Kitty, `Super+P` opens Noctalia's launcher, and `Super+Shift+Delete` locks.
4. Copy `wallhaven-2y2wg6_1920x1080.png` to Chan's `~/Pictures/Wallpapers/`.
   The image is not in the repository. Noctalia resolves the wallpaper and
   `~/Pictures/Screenshots` relative to each user's home automatically.

For later system changes use `sudo nixos-rebuild switch --flake .#ramannadesa`
first. Home Manager-only changes need only the `chan` switch.

The firewall allows incoming SSH on `wlo1` only. On trusted Wi-Fi, check the
VivoBook’s current address with `ip -br -4 addr show wlo1` and connect from
the other machine with `ssh chan@<address>`.

Edit [Hyprland’s Lua settings](config/hyprland/hyprland.lua) directly. Home
Manager links `~/.config/hypr/live` to `~/Nix/config/hyprland` and generates
`~/.config/hypr/hyprland.lua` for the systemd session hooks and loader.
Lua edits need no rebuild. Run `Hyprland --verify-config` after activation to
check the whole configuration, or `hyprctl reload` in a running session to
reload it manually.

## Pinned packages

Most Nix-managed packages are pinned together by the Nixpkgs revision in
[`flake.lock`](flake.lock). These packages and plugins have individual pins;
the linked Nix files and lock file are the source of truth.

| Package or plugin | Current pin | Where to update it |
| --- | --- | --- |
| Claude Desktop | `20.3155.1` | [`claude-desktop.nix`](modules/packages/claude-desktop.nix) |
| Codex Desktop | `26.1218.51550`, flake commit `55f3451` | `codex-desktop-linux` in [`flake.lock`](flake.lock), installed by [`gui-dev-tools.nix`](modules/homeModules/gui-dev-tools.nix) |
| OpenCode Desktop | [`2.6.7`](https://github.com/anomalyco/opencode/releases/tag/v2.6.7) Linux x86-64 AppImage | [`opencode-desktop.nix`](modules/packages/opencode-desktop.nix) |
| Airmux | Linux: [`linux-0.2.3`](https://github.com/Oungseik/airmux/releases/tag/linux-0.2.3) binaries; macOS: `0.2.3-unstable-2026-09-12`, commit `77832c6` | [`airmux.nix`](modules/packages/airmux.nix) |
| Television | [`0.15.9`](https://github.com/alexpasmantier/television/releases/tag/0.15.9) x86-64 Linux musl binary | [`television.nix`](modules/packages/television.nix); update the archive and asset hashes together |
| Bun | [`1.5.0`](https://github.com/oven-sh/bun/releases/tag/bun-v1.5.0) x86-64 Linux baseline and Apple Silicon binaries | [`bun-module.nix`](modules/homeModules/developmentEnvironments/bun-module.nix); uses Nixpkgs when it provides 1.5.0 or newer |
| vscode-js-debug | `1.151.0` | [`vscode-js-debug.nix`](modules/packages/vscode-js-debug.nix) uses the [standalone DAP release](https://github.com/microsoft/vscode-js-debug/releases) |
| Outline Manager | `1.23.0` | [`outline-manager.nix`](modules/packages/outline-manager.nix); mutable download URL |
| Gruvbox Plus icons | `6.7.0` | [`gruvybox-plus.nix`](modules/packages/gruvybox-plus.nix) |
| ZedBrains Mono | `1.0` label | [`zedbrains-mono.nix`](modules/packages/zedbrains-mono.nix); font files are bundled locally |
| soulseek-rs | `22.0.0` | [`soulseek-rs.nix`](modules/packages/soulseek-rs.nix); installed by the `oung` Home Manager profile |
| Yazi full-border plugin | commit `1ef5fe0` | [`cli-utils-module.nix`](modules/homeModules/cli-utils-module.nix) |
| Yazi Starship plugin | commit `db3526e` | [`cli-utils-module.nix`](modules/homeModules/cli-utils-module.nix) |

[`gui-dev-tools.nix`](modules/homeModules/gui-dev-tools.nix) installs the pinned
[`ilysenko/codex-desktop-linux`](https://github.com/ilysenko/codex-desktop-linux)
default package directly with its upstream dependency pins. Launch it with
`codex-desktop` or the **ChatGPT Community** desktop entry after switching
Home Manager. It uses its bundled Codex backend
independently of any separately installed terminal CLI. It shares the upstream
Codex user profile, so fully exit the official ChatGPT app before launching it.

The `oung` profile uses the official **OpenCode Desktop** AppImage with its
bundled CLI. Launch it with `opencode-desktop` or the **OpenCode** desktop entry.

To update pins:

- Update shared Nixpkgs and Home Manager with `nix flake update nixpkgs home-manager`.
- Keep Noctalia v5 on the shared Nixpkgs pin for both Linux profiles.
- Update Codex Desktop with `nix flake update codex-desktop-linux`, then switch
  Home Manager; no NixOS rebuild is needed for this package.
- For the other fetched packages and plugins, update the version or commit and
  the corresponding source hash in the linked file. For Airmux, pin both Linux
  binary hashes and the matching macOS source revision, version, source hash,
  and `cargoHash`. Outline's mutable URL may stop matching its pinned hash.
- Run the [checks below](#check) and apply changes using the order above.

## SSH from Termux

Install OpenSSH in Termux with `pkg install openssh`. Apply the NixOS change on
the laptop with `sudo nixos-rebuild switch --flake .#hongsawatoi`. On the same
Wi-Fi network, connect from Termux with `ssh oung@192.168.99.192` and enter
your laptop account password. Replace the address with the laptop's current
Wi-Fi IPv4 address from `ip -4 addr show wlp1s0`. Root login is disabled;
port 22 is allowed through the firewall on `wlp1s0` only. Avoid using
untrusted Wi-Fi while this service is enabled.

## Check

```sh
just check-nixos
just check oung
just check chan
just check khinlapyaewon  # on the MacBook Neo
```
