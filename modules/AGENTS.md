# Nix module tree

## Purpose

Implement flake outputs as composable feature modules discovered recursively by `import-tree`.

## Ownership

- `flake-parts.nix` defines package outputs for `x86_64-linux`, `aarch64-linux`, and `aarch64-darwin` and the mergeable `flake.homeModules` and `flake.homeConfigurations` options. It exposes `packages.tack` from shared Nixpkgs for `just tack` without installing it in any profile.
- `home/` composes Home Manager profiles and owns per-user settings, including Git identities.
- `hosts/` composes NixOS systems: `shared.nix` owns reusable host settings, while each host owns its hostname, user accounts, hardware, filesystems, interface-specific firewall rules, and state version.
- `nixosModules/` owns reusable system features. Its Niri feature provides `xwayland-satellite` for on-demand X11 compatibility. Its Waydroid feature enables containerized Android apps with nftables networking for current kernels.
- `hongsawatoi` and `suvannabhumi` compose `nixosModules.gaming` for native and 32-bit graphics and GameMode. Importing this module also loads `ntsync` at boot for compatible Wine and Proton runners. The standalone `oung` profile composes `homeModules.gaming` for emulators and Windows game launchers. The user activates gaming changes on their machines.
- `packages/` owns custom package outputs, including Airmux, Claude Desktop, the OpenCode Desktop and Outline Manager AppImage wrappers, the soulseek-rs and Television static musl binaries, the gruvbox-plus icon pack, and the locally bundled four-face ZedBrains Mono font family.
- `homeModules/` is delegated to its child DOX.

## Local Contracts

- Every Nix file below this directory is auto-imported; each must be a valid flake-parts module without manual import wiring.
- Export stable, unique names through `flake.homeModules`, `flake.nixosModules`, `flake.homeConfigurations`, `flake.nixosConfigurations`, or `perSystem.packages`.
- Defining a module does not enable it. Compose Home Manager features in the applicable profile under `home/` and NixOS features in the applicable file under `hosts/`.
- Organize reusable modules by feature rather than building monolithic host or desktop modules; profiles gain behavior by composing the required features.
- Keep `flake.nixosConfigurations` and `flake.homeConfigurations` independent; do not embed Home Manager into the NixOS configuration.
- Keep machine and system settings in `hosts/` or `nixosModules/`; keep user programs and settings in `home/` or `homeModules/` so they can switch without rebuilding NixOS.
- Change `system.stateVersion` or `home.stateVersion` only as part of an explicit migration.
- `hosts/shared.nix` allows unfree packages on all NixOS hosts regardless of desktop selection.
- `hosts/shared.nix` schedules weekly Nix garbage collection on all hosts. Express the seven-day generation cutoff as `--delete-older-than 7d`.
- The `hongsawatoi` host enables SSH with password or key login for `oung`, denies root login, and exposes port 22 through the firewall only on its `wlp1s0` Wi-Fi interface. Keep optional tablet public keys in `~oung/.ssh/authorized_keys` outside the Nix store.
- Keep `power-profiles-daemon` available on all NixOS hosts for manual profile selection. Do not set or hold a profile at startup or on charger or battery events. UPower charge limits are independent.
- `hosts/suvannabhumi.nix` contains the machine's generated ext4 root, VFAT boot, and swap configuration, registers `oung`, and permits inbound SSH (TCP 22) and mDNS (UDP 5353) only on its `wlp194s0` Wi-Fi interface. Restrict Avahi's `suvannabhumi.local` address publication to that interface; leave global firewall opening and user service publishing disabled. The name differs from `hongsawatoi` because the Wi-Fi card sits on PCI bus `c2`; verify with `ip -br link` on the target host before scoping interface rules.
- Keep `suvannabhumi` access off at boot, including socket activation. Avahi (LAN) and Cloudflare (remote) each require `sshd.service`; stop the listener and Avahi socket when unneeded. Start either or both routes through `tv access` as `oung`. Keep the other hosts' SSH startup independent.
- `cloudflared-suvannabhumi` runs the remotely managed `suvannabhumi` tunnel using systemd `LoadCredential` from `~oung/.config/cloudflared/suvannabhumi.token` outside the flake. Wait for the connector's `READY=1` notification with a 30-second startup timeout. Route only `ssh.mondevhub.com` to `127.0.0.2:22` behind owner-only Cloudflare Access and connector token validation. Require SSH key login as `oung` there; preserve Wi-Fi login and keep V2Ray independent.
- `suvannabhumi` selects `nixosModules.sddmWayland` from `sddm-module.nix` for a Weston greeter with the shared Catppuccin theme. Keep Niri as the user session.
- `suvannabhumi` ignores lid closure on external power for remote work and provides `ghostty.terminfo` for the Mac. Keep battery lid behavior unchanged.
- `hongsawatoi`, `suvannabhumi`, and `ramannadesa` each select `pkgs.linuxPackages_latest` from the flake's pinned nixpkgs.
- On `hongsawatoi` and `suvannabhumi`, use `sensors` from `lm_sensors` to read sensors exposed by the kernel.
- On `hongsawatoi`, load `config.boot.kernelPackages.msi-ec` for EC firmware `155LEMS1.106`. Noctalia's charge-threshold switch enables the `BAT1` UPower preset (70% start, 80% stop).
- Waydroid is disabled on `suvannabhumi`.
- `nixosModules.desktop` provides BlueZ and Blueman. In the same `desktop-module.nix`, `nixosModules.bluetoothOnDemand` keeps the radio off at boot and skips the login applet while allowing D-Bus activation.
- `suvannabhumi` selects `nixosModules.bluetoothOnDemand`. Set BlueZ `General.KernelExperimental` to the ISO socket UUID only for LE Audio. Keep Classic Bluetooth input devices subject to bonding.
- On `suvannabhumi`, the UPower preset for `BAT0` starts charging below 75% and stops at 80%. Noctalia's charge-threshold switch enables the preset.
- `hosts/ramannadesa.nix` registers only `chan` and uses SDDM, Hyprland, and NetworkManager without the development ports or custom DNS in `nixosModules.networking`. Allow SSH on TCP port 22 only through its `wlo1` Wi-Fi interface. Keep its generated Intel hardware settings and UUIDs for ext4 root, VFAT boot, and swap inline and specific to the VivoBook.
- On `ramannadesa`, disable Wi-Fi power saving in the host’s NetworkManager settings to avoid latency spikes on the Realtek RTL8821CE.
- `ramannadesa` enables Intel DMA remapping with the host-specific `intel_iommu=on` kernel parameter.
- All three hosts import `nixosModules.kernelModuleCertificates`. Embed the selected module tree’s certificates without forcing signature enforcement. Keep the generation’s `kernel` link and `boot.json` entry aligned. On `hongsawatoi`, include the replacement driver’s `updates/msi-ec.ko.cer` via `boot.extraModuleCertificates` because the aggregate bundle omits it.
- `nixosModules.hyprland` installs the compositor and portal together from shared Nixpkgs. Home Manager owns session integration and links the live Lua configuration.
- `nixosModules.networking` disables Wi-Fi power saving (`networkmanager.wifi.powersave = false`) so the `rtw89` adapter avoids the latency and jitter seen with the default setting.
- The `oung` profile exposes `~/.local/bin` on the shell path, installs `soulseek-rs`, and composes Niri with Noctalia v5. It selects `homeModules.udiskieOnDemand` for manual automounting, `homeModules.music` for [on-demand local music](../README.md#local-music), and `homeModules.helix` for an optional `hx` editor alongside Neovim.
- The standalone `chan` profile targets `/home/chan` on `x86_64-linux`. It composes Hyprland with `homeModules.noctalia` and its own writable Noctalia configuration. It imports `homeModules.cliUtils`, `homeModules.git`, `homeModules.tmux`, and `homeModules.browsers`, permits only `google-chrome` as an unfree Home Manager package, and enables Zed directly without Vim mode. It composes `homeModules.neovimTools` without Oung’s personal Neovim checkout or Neovide.
- The `khinlapyaewon` profile targets `aarch64-darwin` and `/Users/khinlapyaewon`. It composes the shared CLI tools, password managers, terminal, Tmux, and Zsh features, installs Neovim, and enables the macOS Ghostty binary. Compose `homeModules.bun` without the rest of the JavaScript toolchain.
- `home/khinlapyaewon.nix` composes `homeModules.ssh` and `homeModules.sshPorts`. It owns `sshDevHosts.suvannabhumi`, the `home-dev` alias, the five default loopback ports, and the Mac shortcuts. Export `SSH_PORTS_DEFAULT_HOST=suvannabhumi` through `home.sessionVariables`, set `sshPortShortcuts.ssh-ports-lan` to `suvannabhumi-lan`, and keep `ssh-home-dev-lan` as the Zsh alias for `ssh home-dev-lan`. Keep the [setup and port list](../README.md#remote-development-from-the-macbook-neo) in sync. Never start or attach tmux from SSH; leave that to the project's Nix shell workflow.
- `packages.airmux` uses `Oungseik/airmux` for `init` and `clean`. Pin the static musl release binaries for x86_64 and aarch64 Linux; build the corresponding commit from source on macOS. Update both binary hashes and the macOS version, revision, source hash, and `cargoHash` together.
- `packages.diffbandit` prefers shared Nixpkgs when it meets the pinned version. Otherwise use the x86-64 Linux GitHub release, updating its version and SHA-256 together.
- `packages.television` installs the upstream x86-64 Linux musl `tv` binary and manual. Use the same release tag for channel definitions and shell templates only; update both hashes together without compiling Rust.
- `packages.opencode-desktop` wraps the official `anomalyco/opencode` x86-64 Linux AppImage with its bundled CLI and icons. Pin the release version and SHA-256 together. Keep the desktop entry targeting `opencode-desktop %u` to avoid invoking a separate `opencode` CLI.
- `packages.outline-manager` wraps the x86-64 AppImage with its desktop launcher and icon. The upstream stable URL is mutable; update the package version and fixed hash together.
- `packages.vscode-js-debug` wraps Microsoft's standalone `js-debug-dap-v<version>.tar.gz` with Node.js from shared Nixpkgs. Update the release version and archive hash together in `packages/vscode-js-debug.nix`.
- `nixosModules.throne` enables Throne with TUN support on `ramannadesa`. `hongsawatoi` and `suvannabhumi` use `nixosModules.vpn`, which imports `nixosModules.throne` and adds Outline Manager and sshuttle. Preserve `oung`’s app-managed Throne login autostart on `suvannabhumi` for internet access.

## Work Guidance

- Put runtime dependencies in the same scope as their consumer: `home.packages` for user features and `environment.systemPackages` for system features.
- Keep `nixosModules.desktop` focused on shared system services and `homeModules.desktop` focused on shared user tools and services; both desktop bases must remain compositor- and display-manager-independent.
- `nixosModules.desktop` enables Thunar and Tumbler for file thumbnails on every NixOS host. Keep Yazi and its file manager shortcuts in Home Manager.
- `nixosModules.desktop` enables I²C devices with native NixOS group/seat udev permissions for DDC/CI monitor control, independently of the desktop shell.
- `hosts/hongsawatoi.nix` adds `oung` to `i2c` for DDC/CI access without sudo; activate the NixOS configuration and start a fresh login session after changing membership.
- Noctalia v5 authenticates through the system's `login` PAM stack. Keep `security.pam.services.login.enableGnomeKeyring`; no Hyprlock PAM service is needed.
- Compose graphical hosts with one display-manager module and whichever compositor features the profile needs.
- Keep compositor-specific behavior in separate feature modules so adding or replacing a compositor does not duplicate or disturb shared desktop behavior.

## Verification

- Run `just check-nixos` for system or package changes. For shared input or platform changes, also run `nix flake check --no-build --all-systems`.
- After a kernel change on `hongsawatoi`, verify `modinfo -n msi-ec` resolves under `updates/` and `udevadm info -q property /sys/class/power_supply/BAT1` includes `CHARGE_LIMIT=70,80`. Expect `/sys/module/msi_ec/taint` to report `O` (out-of-tree), not `E` (unverified).
- Run `nix run .#airmux -- --help` and confirm `init` and `clean` are listed after an Airmux update.
- Run `nix run .#opencode-desktop -- --version` on x86-64 Linux after updating OpenCode Desktop.
- Run `nix run .#diffbandit -- --version` and check `git diffbandit --version` with the package on `PATH` after a DiffBandit update.
- Run `nix run .#television -- --version` on x86-64 Linux after updating Television.
- Run `nix build --no-link .#vscode-js-debug` to check the packaged `js-debug` launcher after a debugger update.
- Run `just check oung` and `just check chan` for Linux Home Manager changes.
- Run `just check khinlapyaewon` on macOS for changes to that profile.
- For Mac SSH changes, compare `ssh -G home-dev` and `ssh -G home-dev-lan` for identical forwards and host-key checks but distinct routes. On shared Wi-Fi test `ssh suvannabhumi-lan hostname` and a browser preview with `ssh-home-dev-lan`.
- After an SDDM change on `suvannabhumi`, log into Niri and wait 15 seconds. Check `loginctl list-sessions` for no lingering greeter and `journalctl -b -u display-manager` for no `sddm-helper exited with 9`.
- On `suvannabhumi`, verify `sshd`, `avahi-daemon`, `avahi-daemon.socket`, and `cloudflared-suvannabhumi` are inactive after boot and **Stop All**. Test the [access modes](../README.md#remote-development-from-the-macbook-neo) locally before relying on remote access. In an isolated VM, check failed tunnel starts with missing and invalid credentials both from off and with LAN active.
- For Cloudflare access changes, start remote access, check `cf tunnels list`, confirm unauthenticated HTTPS at `ssh.mondevhub.com` redirects to Access, and test `ssh suvannabhumi hostname` and a browser preview over the hotspot with V2Ray enabled.

## Child DOX Index

- [`homeModules/AGENTS.md`](homeModules/AGENTS.md) — reusable Home Manager feature modules and optional development environments.
