# meta-flake

Central pin set for the inputs **shared by more than one** of my flakes.
Project-specific inputs stay in the project that uses them.

Currently shared and therefore managed here:

| Input | Used by |
| --- | --- |
| `nixpkgs` | every flake |
| `flake-parts` | nixos-configs, dev-flake, POSIX, ... |
| `treefmt-nix` | nixos-configs, dev-flake, POSIX, ... |

Everything else (`home-manager`, `disko`, `sops-nix`, `nixvim`, ...) is pinned
by the flake that actually needs it.

```
             ┌──────────────┐
             │  meta-flake  │  flake.lock = the only place shared versions are bumped
             └──────┬───────┘
        --inputs-from│--inputs-from
     ┌──────────────┴──────────────┐
     ▼                             ▼
 nixos-configs                  dev-flake
 (nixpkgs, flake-parts,     (nixpkgs, flake-parts,
  treefmt-nix)               treefmt-nix)
```

## How consumers use it

A consumer does **not** add `meta` as an input. It declares the shared inputs
as *indirect* refs instead of pinning a commit:

```nix
{
  inputs = {
    nixpkgs.url = "nixpkgs";
    flake-parts.url = "flake-parts";
    treefmt-nix = {
      url = "treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Project-specific inputs keep their normal pinned url
    home-manager = {
      url = "github:nix-community/home-manager/5f5abf5...";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

Updates then read the locked inputs of meta-flake:

```bash
nix flake update --inputs-from git+https://git.proteus.eu.org/proteus/meta-flake
```

`--inputs-from` exposes meta-flake's locked inputs as registry entries, so
`nixpkgs`, `flake-parts` and `treefmt-nix` resolve to exactly the commits
pinned here. There is no `inputs.meta` node in the consumer's lock file.

Every consumer's justfile wraps this:

```make
meta_flake := env_var_or_default("META_FLAKE", "git+https://git.proteus.eu.org/proteus/meta-flake")

# Update all inputs (shared inputs come from meta-flake)
up:
    nix flake update --inputs-from {{ meta_flake }}

# Update specific input(s), e.g. `just upp nixpkgs`
upp +input:
    nix flake update --inputs-from {{ meta_flake }} {{ input }}
```

## Updating

Shared versions are bumped **here**, nowhere else:

```bash
just up
# review, commit, push
```

Then pull the new pins into each consumer:

```bash
just up
```

`nix flake update <input>` in a consumer only makes sense with
`--inputs-from`, otherwise the indirect refs are resolved from the global
flake registry instead of meta-flake.

## How it works / caveats

- A plain `nix flake update` in a consumer does **not** know about meta-flake.
  For `nixpkgs` that silently falls back to the global registry (upstream
  `NixOS/nixpkgs`, not the `magic0whi` fork). Always use `just up`/`just upp`
  or pass `--inputs-from` explicitly.
- Once `flake.lock` is committed, `nix build`/`nix eval` don't need
  meta-flake or the registry: they use the locked commits.
- `flake.lock` records `original = { type = "indirect"; id = "..."; }` for the
  shared inputs, so don't be surprised when it differs from a pinned url.
- Tests confirmed with Lix 2.96: meta-flake's entries override the global
  registry for matching names, and the consumer gets meta-flake's **locked**
  commits (not just its input URLs).
- Until meta-flake is pushed, use a local override:
  `META_FLAKE=path:/path/to/meta-flake just up`.

## Rules

- **Only add an input here if at least two flakes use it.** Otherwise it
  belongs in the flake that uses it.
- **Do not add consumer flakes** (`nixos-configs`, `dev-flake`, ...) to this
  flake. They depend on meta-flake, so that would create a cycle.
