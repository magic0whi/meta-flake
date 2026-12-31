_final: prev: {
  inherit
    ((prev.lixPackageSets.override {
      inherit (prev)
        nixpkgs-review
        nix-fast-build
        colmena
        ;
    }).latest
    )
    lix
    nixpkgs-review
    nix-eval-jobs
    nix-fast-build
    colmena
    ;
}
