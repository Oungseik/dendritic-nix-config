{ ... }:
{
  flake.homeModules.desktop = { pkgs, lib, ... }: {
    home.packages = with pkgs; [
      ddcutil
      superfile
      wl-clipboard
    ];

    xfconf.settings.thunar.misc-thumbnail-mode = lib.mkDefault "THUNAR_THUMBNAIL_MODE_ONLY_LOCAL";

    services = {
      polkit-gnome.enable = lib.mkDefault true;
      udiskie = {
        enable = true;
        tray = "never";
        settings.program_options.file_manager = lib.getExe pkgs.thunar;
      };
    };
  };
}
