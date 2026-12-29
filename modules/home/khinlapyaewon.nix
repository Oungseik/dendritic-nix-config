{ inputs, self, ... }:
{
  flake.homeConfigurations.khinlapyaewon = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = inputs.nixpkgs.legacyPackages.aarch64-darwin;
    modules = [
      self.homeModules.khinlapyaewon
      self.homeModules.bun
      self.homeModules.cliUtils
      self.homeModules.passwordManagers
      self.homeModules.ssh
      self.homeModules.sshPorts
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
    sshDevHosts.suvannabhumi = {
      devAlias = "home-dev";
      cloudflareHost = "ssh.mondevhub.com";
      lanHost = "suvannabhumi.local";
      user = "oung";
      identityFile = "~/.ssh/id_ed25519_suvannabhumi";
      ports = [
        3000
        4173
        5173
        6006
        8080
      ];
    };
    home.sessionVariables.SSH_PORTS_DEFAULT_HOST = "suvannabhumi";
    sshPortShortcuts.ssh-ports-lan = "suvannabhumi-lan";
    programs.zsh.shellAliases.ssh-home-dev-lan = "ssh home-dev-lan";
    programs.home-manager.enable = true;
  };
}
