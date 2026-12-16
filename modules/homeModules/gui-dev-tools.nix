{ inputs, self, ... }:
{
  flake.homeModules.guiDevTools =
    { lib, pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      enableRune = false;
    in
    {
      home.packages =
        with pkgs;
        [
          self.packages.${system}.claude-desktop
          inputs.codex-desktop-linux.packages.${system}.default
          antigravity-cli
          # antigravity-ide-fhs
          # vscode-fhs
          # code-cursor-fhs
        ]
        ++ lib.optional (enableRune && system == "x86_64-linux") self.packages.${system}.opencode-rune;

      programs.zed-editor = {
        enable = true;
        userSettings.vim_mode = true;
      };
    };
}
