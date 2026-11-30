{
  description = "Shared flake inputs (nixpkgs, flake-parts, treefmt-nix) for my flakes";

  inputs = {
    # Pinned as of 2026-11-30, branch: nixos-unstable
    nixpkgs.url = "github:magic0whi/nixpkgs/nixos-unstable";

    # Pinned as of 2026-11-12
    flake-parts = {
      url = "github:hercules-ci/flake-parts/ea2630b7470978622c7689a1ff75d2b389175399";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    # Pinned as of 2026-11-29
    treefmt-nix = {
      url = "github:numtide/treefmt-nix/36bb2486e0426bb2b4bee60f62378aa45f8a74e2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
        "riscv64-linux"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-rs);
    };
}
