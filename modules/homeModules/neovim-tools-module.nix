{ ... }: {
  flake.homeModules.neovimTools =
    { pkgs, ... }:
    {
      home.sessionVariables.EDITOR = "nvim";
      home.packages = with pkgs; [
        neovim
        ripgrep
        tree-sitter

        hurl
        sleek
        sqruff

        lua-language-server
        (markdown-oxide.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./markdown-oxide-relative-links.patch ];
        }))
        kdlfmt
        nixd
        nixfmt
        stylua
        tombi
        vale
        yaml-language-server
      ];
    };
}
