{ inputs, self, ... }:
{
  flake.homeModules.guiDevTools =
    { pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
    in
    {
      home.packages = with pkgs; [
        self.packages.${system}.claude-desktop
        inputs.codex-desktop-linux.packages.${system}.default
        self.packages.${system}.opencode-desktop
        antigravity-cli
        # antigravity-ide-fhs
        # vscode-fhs
        # code-cursor-fhs
      ];

      programs.zed-editor = {
        enable = true;
        userSettings.vim_mode = true;
      };
    };
}
