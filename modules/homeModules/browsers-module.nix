{ ... }:
{
  flake.homeModules.browsers = { pkgs, ... }: {
    home.packages = [ pkgs.google-chrome ];
    programs.firefox.enable = true;
  };
}
