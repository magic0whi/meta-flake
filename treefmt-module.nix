{ treefmt-nix, const }: {
  imports = [ treefmt-nix.flakeModule ];
  perSystem =
    { pkgs, ... }:
    {
      treefmt = {
        projectRootFile = "flake.nix"; # Used to find the project root
        programs = {
          nixfmt = {
            enable = true;
            width = const.lineWidth.hard;
            package = pkgs.nixfmt-rs;
            priority = 0;
          };
          deadnix = {
            enable = true;
            priority = 1;
          };
          nixf-diagnose = {
            enable = true;
            priority = 2;
          };
          prettier = {
            enable = true;
            settings = {
              printWidth = const.lineWidth.hard;
              proseWrap = "always";
            };
            # package = pkgs.prettier.override { plugins = [ ... ]; };
          };
          just.enable = true;
          shfmt = {
            enable = true;
            indent_size = 2;
          };
        };
      };
    };
}
