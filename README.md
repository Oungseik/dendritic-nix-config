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

For `oung`, each Home Manager switch needs network access to install or update
[upstream rustup](https://rustup.rs/) and Rust stable, including `rust-analyzer`,
`rust-src`, `rustfmt`, and Clippy. To pick up a Rust release, run just the
Home Manager command above. No pin update or NixOS rebuild is needed.
Rust lives in `~/.cargo` and `~/.rustup` and does not roll back with Home Manager.

Both Linux users (`oung` and `chan`) need a checkout at `~/nix` (lowercase).
When renaming an existing checkout, leave a symlink at the old path so active
links keep working until you switch Home Manager from `~/nix`.

Noctalia uses a separate directory for each Home Manager username:
[`oung`](config/noctalia/oung/) and [`chan`](config/noctalia/chan/).
Home Manager links `~/.config/noctalia` to `~/nix/config/noctalia/<username>`
and `~/.local/state/noctalia/settings.toml` to that directory's `state/settings.toml`.
The settings UI writes directly to your own file. A rebuild never copies the
other user's preferences. Commit your own changes to sync them between machines
using the same username. The [wallpaper images](assets/wallpapers/) are shared;
use `~/nix/assets/wallpapers/` and commit new images with your settings.

**Moving from the shared file:** If you have local Noctalia changes, save a copy
of `~/.local/state/noctalia/settings.toml` outside the checkout before updating.
Restore those changes only in your own directory. From `~/nix`, run
`home-manager switch --flake ".#$(id -un)"` once on each Linux machine, then
re-enter the graphical session. No NixOS rebuild is needed. Later UI changes
need no switch.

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
`~/.config/tmux/tmux.conf`, and `~/.config/ghostty/config`. The Mac profile also
manages `~/.ssh/config`; move or merge existing SSH settings into the included
`~/.ssh/config.local` before switching. For other first-switch conflicts,
move the existing files aside. Put interactive Zsh settings to keep in
`~/.config/zsh/local.zsh`. On macOS, Ghostty also loads
files in `~/Library/Application Support/com.mitchellh.ghostty` after the
Home Manager configuration, so existing settings there can override it.

### Installing `suvannabhumi`

The host module includes the machine's generated hardware configuration. [Host module](modules/hosts/suvannabhumi.nix)

1. Declare the intended user's account in the host module and confirm that `system.stateVersion` matches the first installation release. The firewall permits SSH on `wlp194s0` Wi-Fi, but the [SSH listener starts on demand](#remote-development-from-the-macbook-neo).
2. Run `just check-nixos`. With the configured root and boot partitions mounted at `/mnt` and `/mnt/boot`, install with `sudo nixos-install --flake .#suvannabhumi`.
3. After boot, apply system changes with `sudo nixos-rebuild switch --flake .#suvannabhumi`. If the chosen user is `oung`, run `home-manager switch --flake .#oung`. For another user, configure a Home Manager profile for their Linux account.

### Installing `ramannadesa` (ASUS VivoBook)

`ramannadesa` comes from Rāmaññadesa, “land of the Mon.” `chan@ramannadesa`
uses SDDM, Hyprland, and Noctalia v5. The [host](modules/hosts/ramannadesa.nix)
includes the VivoBook’s generated hardware configuration.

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

For later system changes use `sudo nixos-rebuild switch --flake .#ramannadesa`
first. Home Manager-only changes need only the `chan` switch.

The firewall allows incoming SSH on `wlo1` only. On trusted Wi-Fi, check the
VivoBook’s current address with `ip -br -4 addr show wlo1` and connect from
the other machine with `ssh chan@<address>`.

Edit [Hyprland’s Lua settings](config/hyprland/hyprland.lua) directly. Home
Manager links `~/.config/hypr/live` to `~/nix/config/hyprland` and generates
`~/.config/hypr/hyprland.lua` for the systemd session hooks and loader.
Lua edits need no rebuild. Run `Hyprland --verify-config` after activation to
check the whole configuration, or `hyprctl reload` in a running session to
reload it manually.

## Managing inputs

[Tack](https://github.com/manic-systems/tack) manages the inputs; `flake.nix`
still provides the usual `.#` outputs and `--flake` commands. Sources and
follow rules live in [`.tack/pins.toml`](.tack/pins.toml). Commit the generated
[`.tack/pins.lock.json`](.tack/pins.lock.json) and resolver alongside it.
The root `flake.lock` contains only the root node.

```sh
just tack tree                         # Show locked inputs and follows
just tack look                         # Preview updates without writing
just tack update nixpkgs home-manager  # Update only this pair
just tack update codex-desktop-linux   # Update Codex independently
```

`just tack` runs the shared Nixpkgs version via `nix run .#tack --`. No global
Tack installation is needed. Use `just tack tree` rather than `nix flake metadata`
to inspect dependencies, and `just tack update` rather than `nix flake update`
to update all pins. Review the lock diff and run the [checks](#check) before
switching. A Codex-only update needs only the `oung` Home Manager switch.

To undo the last local pin update, run `just tack undo`. If the flake no
longer evaluates, run `nix run nixpkgs#tack -- undo` from the checkout instead.
This restores pins, not an already activated system or home generation.

Home Manager, Codex Desktop, and `flake-parts` share one `nixos-unstable`
revision. Tack maps both `nixpkgs` and `nixpkgs-lib` to that pin via
`[all_follow]`. The revision stays locked until you update it. Updating
Nixpkgs can rebuild Codex against newer libraries without changing the app
version, which comes from `codex-desktop-linux`.

## Pinned packages

Most Nix-managed packages are pinned together by the Nixpkgs revision in
[`.tack/pins.lock.json`](.tack/pins.lock.json). These packages and plugins have
individual pins; the linked Nix files and lock file are the source of truth.

| Package or plugin | Current pin | Where to update it |
| --- | --- | --- |
| Claude Desktop | `20.3155.1` | [`claude-desktop.nix`](modules/packages/claude-desktop.nix) |
| Codex Desktop | `26.1218.102019`, flake commit `4a88275` | `codex-desktop-linux` in [`.tack/pins.lock.json`](.tack/pins.lock.json), installed by [`gui-dev-tools.nix`](modules/homeModules/gui-dev-tools.nix) |
| OpenCode Desktop | [`2.6.7`](https://github.com/anomalyco/opencode/releases/tag/v2.6.7) Linux x86-64 AppImage | [`opencode-desktop.nix`](modules/packages/opencode-desktop.nix) |
| Airmux | Linux: [`linux-0.2.3`](https://github.com/Oungseik/airmux/releases/tag/linux-0.2.3) binaries; macOS: `0.2.3-unstable-2026-09-12`, commit `77832c6` | [`airmux.nix`](modules/packages/airmux.nix) |
| DiffBandit | [v0.3.0](https://github.com/CoreyKaylor/diffbandit/releases/tag/v0.3.0) x86-64 Linux binary | [`diffbandit.nix`](modules/packages/diffbandit.nix); prefers Nixpkgs at 0.3.0 or newer |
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
default package directly. Launch it with
`codex-desktop` or the **ChatGPT Community** desktop entry after switching
Home Manager. It uses its bundled Codex backend
independently of any separately installed terminal CLI. It shares the upstream
Codex user profile, so fully exit the official ChatGPT app before launching it.

The `oung` profile uses the official **OpenCode Desktop** AppImage with its
bundled CLI. Launch it with `opencode-desktop` or the **OpenCode** desktop entry.

To update pins:

- Use the [input commands above](#managing-inputs) for Nixpkgs, Home Manager,
  and Codex Desktop. Keep Noctalia v5 on shared Nixpkgs for both Linux profiles.
- For the other fetched packages and plugins, update the version or commit and
  the corresponding source hash in the linked file. For Airmux, pin both Linux
  binary hashes and the matching macOS source revision, version, source hash,
  and `cargoHash`. Outline's mutable URL may stop matching its pinned hash.
- Run the [checks below](#check) and apply changes using the order above.

## Local music

For `oung`, MPD reads `~/Music` and mpd-mpris exposes playback controls to the
desktop. Both stay off at login. Run these commands in a terminal without `sudo`:

```sh
music start    # Start both services
rmpc           # Open the terminal player
music stop     # Stop both services when finished
```

Quitting [rmpc](https://github.com/mierak/rmpc) leaves playback running.
Run `rmpc update` while MPD is running to scan for new files.

## Remote development from the MacBook Neo

On the ThinkPad, run `tv access` as `oung`. The preview shows current status
without authentication. Select one action with Enter; changes use normal `sudo`.

| ThinkPad action | Effect |
| --- | --- |
| Open All | Start both Avahi and Cloudflare. |
| Stop All | Stop both routes, the Avahi socket and SSH. |
| Toggle Avahi | Turn Wi-Fi discovery (`suvannabhumi.local`) on or off without changing Cloudflare. |
| Toggle Cloudflare | Turn the remote SSH tunnel on or off without changing Avahi. |

Both routes need SSH. When SSH is off, the preview warns you and starting a
route asks whether to start SSH too. Answer **y** to proceed or press Enter
to cancel. SSH stops automatically when the last route stops.

A new tunnel has 30 seconds to connect to Cloudflare. If startup fails,
`tv access` stops only the services it just started. The picker asks before
stopping an active tunnel, even in a resumed tmux pane. Confirming disconnects
Cloudflare SSH sessions. Stopping the listener does not terminate existing
direct SSH sessions. Turning off Avahi disables mDNS, not SSH by Wi-Fi IP
while the listener is running.

The services survive desktop logout. **Rebooting leaves remote access off**
until someone starts it locally.

Choose the matching route on the Mac. Both use the same SSH key, pinned
ThinkPad host key and `oung` account. There is no automatic fallback.

| Connection | Shell only | Shell with development ports |
| --- | --- | --- |
| Same trusted Wi-Fi, direct SSH | `ssh suvannabhumi-lan` | `ssh home-dev-lan` (Zsh: `ssh-home-dev-lan`) |
| Remote / phone hotspot, Cloudflare Access | `ssh suvannabhumi` | `ssh home-dev` |

On Wi-Fi, macOS resolves `suvannabhumi.local` via mDNS. The ThinkPad advertises
its address on `wlp194s0` only. The LAN commands skip Cloudflare and need no
fixed IP. For remote access, keep Throne and V2Box on; the Mac uses Cloudflare
Access and the ThinkPad's outbound tunnel. Neither route needs router port
forwarding or public development ports.

The [Mac profile](modules/home/khinlapyaewon.nix) defines the ThinkPad as
`sshDevHosts.suvannabhumi`. To configure another host with the same two
routes, add a record with a distinct host name and development alias. The
[SSH module](modules/homeModules/ssh-module.nix) generates both aliases and
their `-lan` variants. Home Manager rejects duplicate aliases, including
`-lan` names and case-only differences. You don't need a record just to use
`ssh-ports`.

### One-time setup at home

**Cloudflare.** The remotely managed tunnel `suvannabhumi` serves only
`ssh.mondevhub.com` → `ssh://127.0.0.2:22`, with `http_status:404` as the
fallback. Keep the proxied CNAME pointed at the tunnel. Protect that exact
hostname with a self-hosted Access application allowing only the owner's
email via one-time PIN. Require the application's audience and team in the
connector's Access validation. Do not expose individual development servers.

**ThinkPad.** As `oung`, keep the connector token (not the account API key)
in `~/.config/cloudflared/suvannabhumi.token`, mode `0600`, outside Git and
the Nix store. If restoring the machine, obtain the token for `suvannabhumi`
from Cloudflare's tunnel dashboard or `cf tunnels token get <tunnel-id>`.
Store only the raw token, without quotes. The systemd service skips startup
if the file is missing or empty and loads it as a runtime credential.
Apply the change **locally** because switching can interrupt remote access.

```sh
sudo nixos-rebuild switch --flake .#suvannabhumi
home-manager switch --flake .#oung
tv access  # Select Open All to test both routes
systemctl status sshd avahi-daemon cloudflared-suvannabhumi
ip -br -4 addr show wlp194s0
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

After rotating a token, run
`sudo systemctl try-restart cloudflared-suvannabhumi` to reload it only if running. Check
`journalctl -u cloudflared-suvannabhumi -n 30` and `cf tunnels list` for
connectivity. Only `oung` can log in through the tunnel, by SSH key.

**Mac.** On trusted Wi-Fi, use the ThinkPad's actual Wi-Fi IP below. If you
already have the Mac key and authorized it on the ThinkPad, skip key creation
and installation. To pin the host key under the alias `suvannabhumi`, compare
the fingerprint with the ThinkPad's output **before** accepting it.

```sh
# Only for a new key (choose a passphrase):
mkdir -p ~/.ssh
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_suvannabhumi

# Pin the ThinkPad host key; replace the example IP:
ssh -o HostKeyAlias=suvannabhumi -o HostKeyAlgorithms=ssh-ed25519 oung@192.168.1.42 hostname

# Only if the Mac key isn't authorized yet:
ssh -o HostKeyAlias=suvannabhumi oung@192.168.1.42 \
  'umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys' \
  < ~/.ssh/id_ed25519_suvannabhumi.pub
```

[Apply the Mac profile](#apply) and open a new Zsh session. On the same Wi-Fi,
run `ssh suvannabhumi-lan hostname` and expect `suvannabhumi`. If multicast
is blocked, try `ssh -o HostName=192.168.1.42 home-dev-lan` with the actual
Wi-Fi IP. Both devices must be allowed to reach each other.

From the hotspot, run `ssh suvannabhumi hostname`, complete Cloudflare sign-in
in the browser and expect `suvannabhumi`.

### Daily use

Before leaving, check Cloudflare in `tv access`. If it is off, select
**Toggle Cloudflare** or choose **Open All** for both routes. Test the
connection from the Mac. Leave the ThinkPad plugged in with a live Internet
connection. **Lock it manually** (`Super+Shift+Delete`) before leaving.
Closing the lid on AC power does not suspend the ThinkPad; battery behavior
is unchanged. Test with the lid closed before traveling. Select **Stop All**
when finished.

Use `ssh-home-dev-lan` on the same Wi-Fi or `ssh home-dev` remotely.
Close the previous development session before switching routes: both bind
the same local ports. SSH opens a normal shell and never starts or attaches
tmux. On the ThinkPad, `cd` into the project and enter its Nix shell before
starting or resuming that project's tmux session.

Keep the dev server, API and Storybook bound to `localhost`, not `0.0.0.0`.
The Mac's browser uses the same URLs, including Vite's live reload:

| Service | Mac URL |
| --- | --- |
| SvelteKit / Vite | http://localhost:5173 |
| Vite preview | http://localhost:4173 |
| Storybook | http://localhost:6006 |
| API | http://localhost:3000 or http://localhost:8080 |

### Extra ports on demand

`ssh-ports` and `ssh-ports-lan` are standalone commands, so you can run them
from any shell or script. Run `ssh-ports --help` for usage. Give `ssh-ports`
an SSH alias, hostname or `user@host` followed by one or more ports. It uses
that destination's SSH settings without opening a remote shell. Choose an
alias without configured forwards if you only want the requested ports.
On macOS both commands use Apple's `/usr/bin/ssh` so they support Keychain
settings in `~/.ssh/config.local`.

```sh
ssh-ports devbox 4000 8000            # SSH alias
ssh-ports user@server.example 5001:5000  # Local 5001 → remote 5000
```

The Mac session sets `SSH_PORTS_DEFAULT_HOST=suvannabhumi` so you can omit
the destination. In a script without that environment variable, use the
explicit alias. Neither shortcut rebinds the five default development ports.

```sh
ssh-ports-lan 4000 5000 8000  # Same Wi-Fi: ssh-ports suvannabhumi-lan ...
ssh-ports 4000 5000 8000      # Cloudflare: ssh-ports suvannabhumi ...
```

Use `PORT` for the same port on both machines or `LOCAL:REMOTE` to remap it
(1–65535). These commands bind only `127.0.0.1` on the Mac and connect to
`localhost` on the remote host. Use `127.0.0.1` in the browser to avoid
reaching a different service on IPv6 `::1`. If any requested IPv4 port is
busy, the command exits. For example, if AirPlay uses port 5000, run
`ssh-ports-lan 4000 5001:5000` and open `http://127.0.0.1:5001` for the
ThinkPad's port 5000.

Keep the command running while browsing. Press **Ctrl+C** to release its ports
without closing your other SSH sessions. After a network drop, rerun the SSH
commands you need. Processes running in tmux survive the disconnect; resume
them through the project's Nix shell as usual.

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
