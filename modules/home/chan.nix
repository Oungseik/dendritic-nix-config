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
      self.homeModules.hyprland
      self.homeModules.noctalia
      self.homeModules.terminals
      self.homeModules.theme
      self.homeModules.zsh
    ];
  };

  flake.homeModules.chan =
    { pkgs, ... }:
    {
      home = {
        username = "chan";
        homeDirectory = "/home/chan";
        stateVersion = "27.05";
        packages = [ pkgs.neovim ];
        sessionVariables.EDITOR = "nvim";
      };

      programs.home-manager.enable = true;
      programs.kitty.enable = true;
      programs.zed-editor.enable = true;
    };
}
