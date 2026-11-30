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
        follows     │      follows
     ┌──────────────┴──────────────┐
     ▼                             ▼
 nixos-configs                  dev-flake
 (nixpkgs, flake-parts,     (nixpkgs, flake-parts,
  treefmt-nix)               treefmt-nix)
```

## Usage in a consumer flake

Add the meta flake and turn the shared inputs into `follows` of it. Every
project-specific input keeps its own `url`.

```nix
{
  inputs = {
    meta.url = "git+https://git.proteus.eu.org/proteus/meta-flake";

    # Shared: version now comes from meta-flake's flake.lock
    nixpkgs.follows = "meta/nixpkgs";
    flake-parts.follows = "meta/flake-parts";
    treefmt-nix.follows = "meta/treefmt-nix";

    # Project-specific: unchanged, still pinned here
    home-manager = {
      url = "github:nix-community/home-manager/5f5abf5...";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko/44761d4...";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs: # ...
}
```

`follows` is transitive, so every input that already does
`inputs.nixpkgs.follows = "nixpkgs"` keeps working and ends up on meta-flake's
`nixpkgs`.

## Updating

Shared versions are bumped **here**, nowhere else:

```bash
just up                 # nix flake update
# review, commit, push

# in each consumer
nix flake update meta   # re-reads meta-flake's new flake.lock
```

`nix flake update nixpkgs` in a consumer no longer does anything (the input is
a `follows`, so Nix reports `'nixpkgs' does not match any input`). That is
intentional: there is exactly one lock file to bump for shared inputs.

If you only want to move one shared input, bump and push it here first:

```bash
just upp nixpkgs
```

## Rules

- **Only add an input here if at least two flakes use it.** Otherwise it belongs
  in the flake that uses it.
- **Do not add consumer flakes** (`nixos-configs`, `dev-flake`, ...) to this
  flake. They depend on meta-flake, so that would create a cycle.
