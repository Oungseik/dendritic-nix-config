{ inputs, self, ... }:
{
  flake.homeConfigurations.chan = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfreePackages = [ "google-chrome" ];
    };
    modules = [
      self.homeModules.chan
      self.homeModules.browsers
      self.homeModules.cliUtils
      self.homeModules.desktop
      self.homeModules.git
      self.homeModules.hyprland
      self.homeModules.neovimTools
      self.homeModules.noctalia
      self.homeModules.terminals
      self.homeModules.theme
      self.homeModules.tmux
      self.homeModules.zsh
    ];
  };

  flake.homeModules.chan =
    { ... }:
    {
      home = {
        username = "chan";
        homeDirectory = "/home/chan";
        stateVersion = "27.05";
      };

      programs.git.settings.user = {
        name = "Mi Chan Ei Mon";
        email = "michaneimon@gmail.com";
      };
      programs.home-manager.enable = true;
      programs.kitty.enable = true;
      programs.zed-editor.enable = true;
    };
}
