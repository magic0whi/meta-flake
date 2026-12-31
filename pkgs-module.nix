# Shared pkgs with my configs
{ nixpkgs, ... }:
{
  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import nixpkgs {
        inherit system;
        overlays = [
          (_final: prev: {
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
          })
        ];
        config.allowUnfree = true;
      };
    };
}
