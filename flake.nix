{
  description = "Shared flake inputs (nixpkgs, flake-parts, treefmt-nix) for my flakes";

  inputs = {
    # Upstream URLs are intentionally unpinned; the commits live in flake.lock
    # and `just up` moves them.
    nixpkgs.url = # One of
      "git+https://git.proteus.eu.org/proteus/nixpkgs/?ref=nixos-unstable"
    # "github:magic0whi/nixpkgs/nixos-unstable"
    # "path:/Users/proteus/Proteus/Projects-Ref/nosync/nixpkgs"
    ;
    flake-parts = {
      url = "github:hercules-ci/flake-parts/ea2630b7470978622c7689a1ff75d2b389175399";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix/36bb2486e0426bb2b4bee60f62378aa45f8a74e2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Pinned as of 2026-11-12
    lix-module = {
      url = "git+https://git.lix.systems/lix-project/nixos-module?rev=9311ca94aac0ff3378ab4eea887284d11de94158";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        # Pinned as of 2026-11-29, branch release-2.96
        lix = {
          url = "git+https://git.lix.systems/lix-project/lix?ref=release-2.96&rev=1a4493eca125f7f57225dfaab32db7ef9f43f8d9";
          inputs.nixpkgs.follows = "nixpkgs";
        };
      };
    };
  };

  outputs =
    inputs@{
      flake-parts,
      treefmt-nix,
      nixpkgs,
      lix-module,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { const, ... }:
      let
        treefmt-module = import ./treefmt-module.nix { inherit const treefmt-nix; };
        pkgs-module = import ./pkgs-module.nix { inherit nixpkgs lix-module; };
      in
      {
        # `debug = true` exposes flake parts:
        # - top level: `debug`,
        # - perSystem level: `allSystems`, `currentSystem`
        # debug = true;
        systems = [
          "aarch64-darwin"
          "x86_64-linux"
          "riscv64-linux"
        ];
        imports = [
          ./const-module.nix
          pkgs-module
          treefmt-module
        ];

        flake = {
          inherit const;
          flakeModules = {
            treefmt = treefmt-module;
            pkgs = pkgs-module;
          };
        };
      }
    );
}
