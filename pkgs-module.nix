# Shared pkgs with my configs
{ nixpkgs, lix-module, ... }:
{
  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import nixpkgs {
        inherit system;
        overlays = [ lix-module.overlays.default ];
        config.allowUnfree = true;
      };
    };
}
