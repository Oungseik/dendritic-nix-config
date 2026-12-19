{ self, ... }: {
  flake.homeModules.neovim =
    { pkgs, lib, config, ... }:
    {
      imports = [ self.homeModules.neovimTools ];

      home.packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        self.packages.${pkgs.stdenv.hostPlatform.system}.zedbrains-mono
      ];

      home.activation.cloneNeovimConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        nvimConfig=${lib.escapeShellArg "${config.xdg.configHome}/nvim"}
        if [ ! -e "$nvimConfig" ] && [ ! -L "$nvimConfig" ]; then
          run mkdir -p ${lib.escapeShellArg config.xdg.configHome}
          run ${pkgs.git}/bin/git clone https://github.com/oungseik/neovim-config "$nvimConfig"
        elif [ ! -d "$nvimConfig/.git" ] && [ ! -f "$nvimConfig/.git" ]; then
          echo "Warning: $nvimConfig exists without Git metadata; leaving it untouched." >&2
        fi
      '';

      programs.neovide.enable = true;
      programs.neovide.settings = {
        fork = false;
        frame = "full";
        idle = true;
        maximized = false;
        mouse-cursor-icon = "arrow";
        no-multigrid = false;
        srgb = false;
        tabs = true;
        theme = "auto";
        title-hidden = true;
        vsync = true;
        wsl = false;

        font = {
          normal = [
            "ZedBrainsMono Nerd Font"
            "JetBrainsMono NF"
          ];
          size = 14;
        };

        box-drawing = {
          mode = "native";
          sizes.default = [ 2 3 ];
        };
      };
    };
}
