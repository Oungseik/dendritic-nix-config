# Live application configuration

## Purpose

Keep frequently changed application configuration outside the Nix store so edits take effect without rebuilding Home Manager.

## Ownership

- Each program directory owns mutable configuration linked into its XDG config or state location by a Home Manager module.
- This file owns the shared link and review policy. Child docs own program-specific workflows.

## Local Contracts

- Use this directory only for configuration expected to change frequently.
- Link each program through its Home Manager module with `config.lib.file.mkOutOfStoreSymlink`; the module still owns packages, the link, and stable integration settings.
- Keep stable configuration in its Home Manager module. Move it here only when frequent edits make rebuilds an actual burden.
- Out-of-store links are intentionally mutable and path-dependent; do not describe their contents as Nix-store reproducible.
- Review mutable or UI-generated diffs for credentials and unintended machine-local data before committing.

## Work Guidance

- Leave incidental small configuration diffs uncommitted when committing other work; these mutable files change frequently.
- Edit hand-maintained program sources here and let the out-of-store link expose changes immediately.
- Create a child DOX when a program directory gains its own durable workflow or constraints.

## Verification

## Child DOX Index

- [`hyprland/AGENTS.md`](hyprland/AGENTS.md) — live Lua settings, bindings, and compositor validation.
- [`noctalia/AGENTS.md`](noctalia/AGENTS.md) — per-user Noctalia v5 settings, plugins, and UI validation.
