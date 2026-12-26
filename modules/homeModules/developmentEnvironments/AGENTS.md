# Development environments

## Purpose

Provide independently selectable Home Manager bundles for platform-specific tooling needed by active development work.

## Ownership

- Each platform module owns its language toolchain and related debugging tools.
- `python-module.nix` owns the Python interpreter, its nixpkgs-provided libraries for ad-hoc scripts, and pipx for isolated user applications.

## Local Contracts

- Enable a platform by composing its module in `../../home/oung.nix`; disable it there and rebuild Home Manager when that work ends.
- Environment modules install removable platform tooling, not project source, dependencies, or runtime state.
- Python script libraries come from nixpkgs through `python3.withPackages` in `python-module.nix`. Pipx-managed applications remain user-writable state and survive removal of the module.
- Add a platform module only for a real project, using one independently selectable bundle per platform.
- JavaScript global package directories and Rustup toolchains are intentionally user-writable.
- Use `pkgs.nodejs_26` and Bun as the JavaScript runtimes. Keep JavaScript runtimes and global package managers on shared nixpkgs without separate version pins.
- `javascript-module.nix` installs the flake's `vscode-js-debug` package and links its server to `~/.local/share/debuggers/dapDebugServer.js` for Neovim.
- Rust activation must remain safe during Home Manager dry runs and idempotent on repeated activation.
- Rust activation stays limited to ordinary Rustup install, component, and default commands through Home Manager's dry-run-aware `run` helper; existing toolchain repairs remain manual.
- Debug adapter source paths must come from packages installed by the same module.

## Work Guidance

- Bundle only platform-specific packages required for the active workflow; keep project dependencies and data in the writable project setup.
- Remove an environment from profile composition when it is no longer needed rather than leaving every platform installed.
- Do not create a shared abstraction for unrelated toolchains.

## Verification

- Run `just check oung`.

## Child DOX Index
