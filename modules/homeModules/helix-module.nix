{ ... }:
{
  flake.homeModules.helix =
    { pkgs, ... }:
    let
      language = name: language-servers: { inherit name language-servers; };
      jsServers = [
        "tsrs"
        "oxlint"
      ];
    in
    {
      programs.helix = {
        enable = true;
        settings = {
          theme = "kanagawa";
          keys.normal.space.q = ":quit";
          editor = {
            true-color = true;
            auto-format = false;
            cursor-shape = {
              normal = "block";
              insert = "bar";
            };
            inline-diagnostics.cursor-line = "hint";
          };
        };

        extraPackages = with pkgs; [
          oxlint
          prisma-language-server
          svelte-language-server
        ];

        languages = {
          language-server = {
            # nixd expects an object when it requests workspace settings.
            nixd.config.nixd = { };
            oxlint = {
              command = "oxlint";
              args = [ "--lsp" ];
            };
            # Helix does not share Neovim's per-workspace trust decisions.
            svelteserver.config.isTrusted = false;
            tsrs = {
              command = "tsrs";
              args = [
                "--lsp"
                "-stdio"
              ];
              config.runExternalCode = false;
            };
          };

          language = [
            (language "javascript" jsServers)
            (language "jsx" jsServers)
            (language "typescript" jsServers)
            (language "tsx" jsServers)
            (language "svelte" [
              "svelteserver"
              "oxlint"
            ])
            (language "lua" [ ])
            (language "markdown" [ "markdown-oxide" ])
            (language "nix" [ "nixd" ])
            (language "python" [ ])
            (language "toml" [ "tombi" ])
            (language "yaml" [ "yaml-language-server" ])
          ];
        };
      };
    };
}
