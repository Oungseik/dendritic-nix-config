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
    programs.zsh.shellAliases.ssh-home-dev-lan = "ssh home-dev-lan";
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      includes = [ "config.local" ];
      settings = {
        "home-dev suvannabhumi" = {
          HostName = "ssh.mondevhub.com";
          ProxyCommand = "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";
        };
        "home-dev-lan suvannabhumi-lan" = {
          HostName = "suvannabhumi.local";
          ProxyCommand = "none";
        };
        "home-dev suvannabhumi home-dev-lan suvannabhumi-lan" = {
          HostKeyAlias = "suvannabhumi";
          StrictHostKeyChecking = true;
          User = "oung";
          IdentityFile = "~/.ssh/id_ed25519_suvannabhumi";
          IdentitiesOnly = true;
          ServerAliveInterval = 15;
        };
        "home-dev home-dev-lan" = {
          ExitOnForwardFailure = true;
          LocalForward = map (port: "localhost:${port} localhost:${port}") [
            "3000"
            "4173"
            "5173"
            "6006"
            "8080"
          ];
        };
      };
    };
    programs.home-manager.enable = true;
  };
}
