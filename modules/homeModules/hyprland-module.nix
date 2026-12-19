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

      # Keep Home Manager's session hooks in the generated hyprland.lua.
      extraConfig = ''require("live.hyprland")'';
    };
  };
}
