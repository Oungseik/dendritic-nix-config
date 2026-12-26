{ ... }:
{
  flake.homeModules.gaming =
    { lib, pkgs, ... }:
    {
      # Bottles needs unar via patool. Drop once the pin includes NixOS/nixpkgs#607236.
      nixpkgs.overlays = [
        (final: prev: {
          gnustep-base = prev.gnustep-base.overrideAttrs (old: {
            patches = lib.unique (
              old.patches
              ++ [
                (final.fetchpatch {
                  url = "https://github.com/gnustep/libs-base/commit/bace6f54fd5fb882cb3adc79c87cc82d5c6d9c70.patch";
                  hash = "sha256-+dYOpMulyB2A4O2yILrE0EhrerEmhmN1jY4xwgdxcYo=";
                })
                (final.fetchpatch {
                  url = "https://github.com/gnustep/libs-base/commit/4a61eee44f537e5f83f68d447c29a6e5b6e40fdc.patch";
                  hash = "sha256-f3v4JxHnUnIoyfecXx4B051OKyWXLLpHrUZbP9N4WYI=";
                })
              ]
            );
          });
        })
      ];

      home.packages = with pkgs; [
        pcsx2
        # ppsspp
        # rpcs3
        bottles
      ];

      programs.lutris = {
        winePackages = [ pkgs.wineWow64Packages.stable ];
        defaultWinePackage = pkgs.wineWow64Packages.stable;
        extraPackages = [ pkgs.winetricks ];
      };
    };
}
