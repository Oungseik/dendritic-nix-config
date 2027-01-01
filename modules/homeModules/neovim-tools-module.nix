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
