{ inputs, self, ... }:
{
  flake.homeConfigurations.khinlapyaewon = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = inputs.nixpkgs.legacyPackages.aarch64-darwin;
    modules = [
      self.homeModules.khinlapyaewon
      self.homeModules.bun
      self.homeModules.cliUtils
      self.homeModules.passwordManagers
      self.homeModules.terminals
      self.homeModules.tmux
      self.homeModules.zsh
    ];
  };

  flake.homeModules.khinlapyaewon = { pkgs, ... }: {
    home = {
      username = "khinlapyaewon";
      homeDirectory = "/Users/khinlapyaewon";
      stateVersion = "27.05";
    };

    home.packages = [ pkgs.neovim ];
    programs.ghostty = {
      enable = true;
      package = pkgs.ghostty-bin;
    };
    programs.home-manager.enable = true;
  };
}
