# meta-flake

Central pin set for the inputs shared of my flakes.

## How consumers use it

A consumer does **not** need to add `meta` as an input just to pin the shared inputs. It declares them as _indirect_
refs instead of pinning a commit:

```nix
{
  inputs = {
    nixpkgs.url = "nixpkgs";
    flake-parts.url = "flake-parts";
    treefmt-nix = {
      url = "treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

Updates then read the locked inputs of meta-flake:

```bash
nix flake update --inputs-from git+https://git.proteus.eu.org/proteus/meta-flake
```

`--inputs-from` exposes meta-flake's locked inputs as registry entries, so `nixpkgs`, `flake-parts` and `treefmt-nix`
resolve to exactly the commits pinned here. There is no `inputs.meta` node in the consumer's lock file.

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

`nix flake update <input>` in a consumer only makes sense with `--inputs-from`, otherwise the indirect refs are resolved
from the global flake registry instead of meta-flake.

## Reusing the formatter settings

meta-flake also exports flake modules, so a consumer that does take it as an input can reuse the exact treefmt setup and
the shared constants:

```nix
inputs.meta-flake.url = "git+https://git.proteus.eu.org/proteus/meta-flake";

outputs =
  inputs@{ flake-parts, ... }:
  flake-parts.lib.mkFlake { inherit inputs; } {
    imports = [ inputs.meta-flake.flakeModules.treefmt ];
  };
```
