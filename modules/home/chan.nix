{ inputs, self, ... }:
{
  flake.homeConfigurations.chan = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = inputs.nixpkgs.legacyPackages.x86_64-linux;
    modules = [
      self.homeModules.chan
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
    };
}
