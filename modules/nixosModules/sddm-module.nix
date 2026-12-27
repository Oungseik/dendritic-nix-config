{ ... }:
let
  sddm =
    {
      wayland ? false,
    }:
    { pkgs, ... }: {
      services = {
        xserver.enable = true;
        displayManager.sddm = {
          enable = true;
          enableHidpi = true;
          wayland.enable = wayland;
          extraPackages = [ pkgs.qt6.qtsvg ];
          theme = "catppuccin-mocha-mauve";
        };
      };

      environment.systemPackages = [
        (pkgs.catppuccin-sddm.override {
          flavor = "mocha";
          accent = "mauve";
        })
      ];
    };
in
{
  flake.nixosModules.sddm = sddm { };
  flake.nixosModules.sddmWayland = sddm { wayland = true; };
}
