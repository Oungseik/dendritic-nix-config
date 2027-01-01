{ inputs, self, ... }:
{

  flake.homeConfigurations.oung = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };
    modules = [
      self.homeModules.oung
      self.homeModules.udiskieOnDemand
      self.homeModules.browsers
      self.homeModules.cliUtils
      self.homeModules.communication
      self.homeModules.desktop
      self.homeModules.shellScripts
      self.homeModules.eReader
      self.homeModules.fileShare
      self.homeModules.gaming
      self.homeModules.guiDevTools
      self.homeModules.git
      self.homeModules.helix
      # self.homeModules.hyprland
      # self.homeModules.music
      self.homeModules.neovim
      self.homeModules.niri
      self.homeModules.noctalia
      self.homeModules.passwordManagers
      self.homeModules.screenRecording
      self.homeModules.television
      self.homeModules.terminals
      self.homeModules.theme
      self.homeModules.tmux
      self.homeModules.zsh

      self.homeModules.javascriptDevelopmentEnvironment
      self.homeModules.pythonDevelopmentEnvironment
      self.homeModules.rustDevelopmentEnvironment
      # self.homeModules.goDevelopmentEnvironment
      # self.homeModules.phpDevelopmentEnvironment
    ];
  };

  flake.homeModules.oung =
    { pkgs, ... }:
    {
      home = {
        username = "oung";
        homeDirectory = "/home/oung";
      };

      home.packages = [
        self.packages.${pkgs.stdenv.hostPlatform.system}.soulseek-rs
      ];
      home.sessionPath = [ "$HOME/.local/bin" ];

      home.stateVersion = "27.05";
      programs.git.settings.user = {
        name = "Min Aung Thu Win";
        email = "mhemaungthuwin@gmail.com";
      };
      programs.kitty.enable = true;
      programs.home-manager.enable = true;
    };
}
