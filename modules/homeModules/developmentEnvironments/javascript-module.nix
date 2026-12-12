{ self, ... }: {
  flake.homeModules.javascriptDevelopmentEnvironment =
    { config, pkgs, ... }:
    let
      home = config.home.homeDirectory;
      js-debug = self.packages.${pkgs.stdenv.hostPlatform.system}.vscode-js-debug;
    in
    {
      home.sessionVariables = {
        BUN_INSTALL = "${home}/.bun";
        NPM_CONFIG_PREFIX = "${home}/.npm-global";
        PNPM_HOME = "${home}/.local/share/pnpm";
        YARN_GLOBAL_FOLDER = "${home}/.local/share/yarn/global";
      };
      home.sessionPath = [
        "${home}/.bun/bin"
        "${home}/.npm-global/bin"
        "${home}/.local/share/pnpm"
        "${home}/.yarn/bin"
      ];

      home.file.".local/share/debuggers/dapDebugServer.js".source =
        "${js-debug}/lib/js-debug/src/dapDebugServer.js";

      home.packages = with pkgs; [
        nodejs
        bun
        deno
        pnpm
        prettier
        vscode-langservers-extracted
        js-debug

        stripe-cli
      ];
    };
}
