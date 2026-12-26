{ self, ... }:
{
  flake.homeModules.television =
    { pkgs, ... }:
    {
      programs.television = {
        enable = true;
        package = self.packages.${pkgs.stdenv.hostPlatform.system}.television;
      };
    };
}
