# Tack inputs

## Purpose

Pin the sources consumed by the root flake without changing its deployment interface.

## Ownership

- `pins.toml` declares sources and follow rules. `pins.lock.json` records locked revisions and hashes.
- Tack generates `default.nix` and the ignore rules for local patch links. The root `flake.nix` passes resolved inputs to flake-parts, including through `self.inputs` for `perSystem`.

## Local Contracts

- Map both `nixpkgs` and `nixpkgs-lib` to the root `nixpkgs` pin in `[all_follow]`. Home Manager, Codex Desktop, and flake-parts use the same revision.
- Commit the resolver and lock; do not edit either by hand. Refresh the resolver with `just tack init --resolver` when upgrading Tack.

## Work Guidance

- Run `just tack look` from the repository root. Use `just tack update nixpkgs home-manager` together or name individual pins for unrelated updates.
- Map any differently named Nixpkgs input to the shared pin when adding a dependency.

## Verification

- Check `just tack tree` and `just tack dedup` for a single Nixpkgs revision. Run the root checks for affected systems and profiles.

## Child DOX Index

None.
