# Shared pkgs with my configs
{ nixpkgs, lix-overlay, ... }:
{
  perSystem =
    { system, ... }:
    {
      _module.args.pkgs = import nixpkgs {
        inherit system;
        overlays = [ lix-overlay ];
        config.allowUnfree = true;
      };
    };
}
