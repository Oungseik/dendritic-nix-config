{ ... }: {
  flake.homeModules.cliUtils = { pkgs, ... }: {
    home.packages = with pkgs; [
      dust
      fd
      file
      just
      jq
      lsof
      gnumake
      nix-prefetch-git
      sqlite
      tdf
      unzip
      zip
    ];

    programs.atuin = {
      enable = true;
      enableZshIntegration = true;

      settings = {
        auto_sync = true;
        enter_accept = true;
        sync_frequency = "15m";
        history_filter = [
          # Simple navigation/listing only; preserve compound commands.
          "^[[:blank:]]*(cd|z|zi|ls|la|ll|eza)([[:blank:]]+[^;&|<>$`()\\r\\n]*)?[[:blank:]]*$"
          # Screen/session noise and observed clear typos.
          "^[[:blank:]]*(clear|claer|clar|cler|cleasr|pwd|exit)[[:blank:]]*$"
          # Bare launches add no reusable arguments; keep parameterized calls.
          "^[[:blank:]]*(vi|vim|nvim|lvim|btop|htop|top|fastfetch|yazi|lazygit|tmux|codex|pi|omp|opencode)[[:blank:]]*$"
          # Keep Git mutations and inspections with explicit arguments.
          "^[[:blank:]]*git[[:blank:]]+(status|diff|log|branch)[[:blank:]]*$"
        ];
      };
    };

    programs.btop = {
      enable = true;
      settings.vim_keys = true;
    };

    programs.eza = {
      enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
      icons = "auto";
    };

    programs.fastfetch = {
      enable = true;
    };

    programs.starship = {
      enable = true;
      settings = {
        add_newline = true;
        line_break.disabled = false;
        cmd_duration.disabled = true;
        directory.truncation_length = 5;
        gcloud.disabled = true;
      };
    };

    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
      options = [
        "--cmd"
        "cd"
      ];
    };

    home.shellAliases = {
      z = "cd";
    };

    programs.yazi =
      let
        plugins-repo = pkgs.fetchFromGitHub {
          owner = "yazi-rs";
          repo = "plugins";
          rev = "1ef5fe02a6122f8f3bb47a41056aab3f4b8598bf";
          hash = "sha256-Nz6AvWAiwdmH2HJ2vA3rMfbDDHSkXG20Ml6vc5yrjRM=";
        };
        starship = pkgs.fetchFromGitHub {
          owner = "Rolv-Apneseth";
          repo = "starship.yazi";
          rev = "db3526e0b8b104f9278036ceb285211fc7642720";
          sha256 = "sha256-PAcRqv3yiLsTgGYCG6tGYiq+l3HjT8vSKTn1ntDed0Y=";
        };
      in
      {
        enable = true;
        enableZshIntegration = true;
        settings = {
          mgr.show_hidden = false;
        };

        flavors.kanagawa = pkgs.yaziPlugins.kanagawa;
        theme.flavor.dark = "kanagawa";
        plugins = {
          inherit starship;
          full-border = "${plugins-repo}/full-border.yazi";
        };

        initLua = ''
          require("starship"):setup()
          require("full-border"):setup {
            -- Available values: "plain", "rounded"
            set = "rounded",
          }
        '';
      };

  };
}
