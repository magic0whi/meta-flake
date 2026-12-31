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
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      flake-parts,
      treefmt-nix,
      nixpkgs,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { const, ... }:
      let
        lix-overlay = import ./lix-overlay.nix;
        treefmt-module = import ./treefmt-module.nix { inherit const treefmt-nix; };
        pkgs-module = import ./pkgs-module.nix { inherit nixpkgs lix-overlay; };
      in
      {
        # `debug = true` exposes flake parts:
        # - top level: `debug`,
        # - perSystem level: `allSystems`, `currentSystem`
        # debug = true;
        inherit (const) systems;
        imports = [
          ./const-module.nix
          pkgs-module
          treefmt-module
        ];

        flake = {
          inherit const;
          overlays = {
            lix = lix-overlay;
            default = lix-overlay;
          };
          flakeModules = {
            treefmt = treefmt-module;
            pkgs = pkgs-module;
          };
        };
      }
    );
}
