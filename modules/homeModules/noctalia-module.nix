{
  flake.homeModules.noctalia =
    {
      pkgs,
      config,
      ...
    }:
    let
      configPath = "${config.home.homeDirectory}/nix/config/noctalia/${config.home.username}";
    in
    {
      home.packages = [ pkgs.noctalia ];

      services.polkit-gnome.enable = false;

      xdg.configFile.noctalia.source = config.lib.file.mkOutOfStoreSymlink configPath;
      xdg.stateFile."noctalia/settings.toml".source =
        config.lib.file.mkOutOfStoreSymlink "${configPath}/state/settings.toml";

      programs.btop.settings.color_theme = "noctalia";
    };
}
