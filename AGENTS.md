# DOX framework

- DOX is highly performant AGENTS.md hierarchy installed here
- Agent must follow DOX instructions across any edits

## Core Contract

- AGENTS.md files are binding work contracts for their subtrees
- Work products, source materials, instructions, records, assets, and durable docs must stay understandable from the nearest applicable AGENTS.md plus every parent AGENTS.md above it

## Read Before Editing

1. Read the root AGENTS.md
2. Identify every file or folder you expect to touch
3. Walk from the repository root to each target path
4. Read every AGENTS.md found along each route
5. If a parent AGENTS.md lists a child AGENTS.md whose scope contains the path, read that child and continue from there
6. Use the nearest AGENTS.md as the local contract and parent docs for repo-wide rules
7. If docs conflict, the closer doc controls local work details, but no child doc may weaken DOX

Do not rely on memory. Re-read the applicable DOX chain in the current session before editing.

## Update After Editing

Every meaningful change requires a DOX pass before the task is done.

Update the closest owning AGENTS.md when a change affects:

- purpose, scope, ownership, or responsibilities
- durable structure, contracts, workflows, or operating rules
- required inputs, outputs, permissions, constraints, side effects, or artifacts
- user preferences about behavior, communication, process, organization, or quality
- AGENTS.md creation, deletion, move, rename, or index contents

Update parent docs when parent-level structure, ownership, workflow, or child index changes. Update child docs when parent changes alter local rules. Remove stale or contradictory text immediately. Small edits that do not change behavior or contracts may leave docs unchanged, but the DOX pass still must happen.

## Hierarchy

- Root AGENTS.md is the DOX rail: project-wide instructions, global preferences, durable workflow rules, and the top-level Child DOX Index
- Child AGENTS.md files own domain-specific instructions and their own Child DOX Index
- Each parent explains what its direct children cover and what stays owned by the parent
- The closer a doc is to the work, the more specific and practical it must be

## Child Doc Shape

- Create a child AGENTS.md when a folder becomes a durable boundary with its own purpose, rules, responsibilities, workflow, materials, or quality standards
- Work Guidance must reflect the current standards of the project or user instructions; if there are no specific standards or instructions yet, leave it empty
- Verification must reflect an existing check; if no verification framework exists yet, leave it empty and update it when one exists

Default section order:
- Purpose
- Ownership
- Local Contracts
- Work Guidance
- Verification
- Child DOX Index

## Style

- Keep docs concise, current, and operational
- Document stable contracts, not diary entries
- Put broad rules in parent docs and concrete details in child docs
- Prefer direct bullets with explicit names
- Do not duplicate rules across many files unless each scope needs a local version
- Delete stale notes instead of explaining history
- Trim obvious statements, repeated rules, misplaced detail, and warnings for risks that no longer exist

## Closeout

1. Re-check changed paths against the DOX chain
2. Update nearest owning docs and any affected parents or children
3. Refresh every affected Child DOX Index
4. Remove stale or contradictory text
5. Run existing verification when relevant
6. Report any docs intentionally left unchanged and why

## Project Contract

- This is a personal dendritic Nix flake for the `hongsawatoi` (MSI Modern 15 A5M), `suvannabhumi` (ThinkPad E16 Gen 4), and `ramannadesa` (ASUS VivoBook) NixOS hosts, with independent Home Manager profiles for `oung`, `chan`, and `khinlapyaewon` (MacBook Neo). A profile does not create or share an account across hosts.
- For `oung` and `chan`, deployment is two-phase: switch NixOS first, then switch standalone Home Manager.
- Home Manager-only changes must remain switchable without rebuilding or switching NixOS.
- `flake.nix` stays a thin `flake-parts`/`import-tree` entry point; implementation belongs under `modules/`.
- Use one shared `nixos-unstable` pin for all Nixpkgs consumers. Manage inputs under `.tack/` with `just tack`. Keep `flake.lock` as the Nix-generated root-only lock for the flake entry point.
- Home Manager installs only Noctalia v5 from the shared `nixpkgs` pin. Share the integration, but keep writable settings and plugins separate by Home Manager username (`oung` and `chan`). Do not restore v4, Hyprlock, Hypridle, or automatic idle locking.
- [`topology.md`](topology.md) explains the MacBook-to-ThinkPad SSH tunnel and port forwarding. Keep current setup and operating instructions in the [README](README.md#remote-development-from-the-macbook-neo).
- `assets/` contains root-owned static inputs, including wallpapers and locally packaged font files. Preserve referenced paths and avoid rewriting binary assets unnecessarily.
- Do not commit new credentials or secrets.

## Work Guidance

- Keep commits small and focused, grouping each logical change with its owning DOX updates.
- Keep `README.md`'s individually pinned package and plugin reference synchronized when their versions or revisions change.
- Register users per host rather than in the shared system module. Generalize only when another real user or host requires it.
- Prefer the smallest declarative Nix change and reuse existing modules before adding files or dependencies.
- `just remove-generations <number>...` removes NixOS system generations; `just remove-hm-generations <number>...` removes standalone Home Manager generations. Neither runs garbage collection.
- Treat hardware identifiers, state versions, and destructive migration steps as machine-specific safety boundaries.
- Keep each host's generated hardware attributes inline in its host module. Set each new host’s initial `system.stateVersion` from its installation release.

## Verification

- `just check-nixos` checks all three NixOS hosts without building.
- `just check oung` and `just check chan` dry-run the Linux Home Manager activation builds.
- `just check khinlapyaewon` dry-runs the MacBook Neo Home Manager activation build on macOS.

## Child DOX Index

- [`.tack/AGENTS.md`](.tack/AGENTS.md) — input sources, shared Nixpkgs policy, generated pins, and the Tack resolver.
- [`modules/AGENTS.md`](modules/AGENTS.md) — dendritic flake outputs, host and user composition, system modules, Home Manager modules, and packages.
- [`config/AGENTS.md`](config/AGENTS.md) — frequently changed, out-of-store application configuration, including Hyprland Lua and per-user Noctalia settings.

All paths not delegated above remain owned by this file.
