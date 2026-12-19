{ ... }:
{
  flake.homeModules.hyprland = { config, ... }: {
    xdg.configFile."hypr/live".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Nix/config/hyprland";

    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      # NixOS supplies the compositor and portal.
      package = null;
      portalPackage = null;
      systemd.enableXdgAutostart = true;

      # Hyprland can resolve the generated loader into /nix/store before looking up modules.
      extraConfig = ''require("${config.xdg.configHome}/hypr/live/hyprland.lua")'';
    };
  };
}
