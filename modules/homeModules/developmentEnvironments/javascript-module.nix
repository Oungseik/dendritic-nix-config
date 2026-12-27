{ self, ... }: {
  flake.homeModules.javascriptDevelopmentEnvironment =
    { config, pkgs, ... }:
    let
      home = config.home.homeDirectory;
      js-debug = self.packages.${pkgs.stdenv.hostPlatform.system}.vscode-js-debug;
    in
    {
      imports = [ self.homeModules.bun ];

      home.sessionVariables = {
        NPM_CONFIG_PREFIX = "${home}/.npm-global";
        PNPM_HOME = "${home}/.local/share/pnpm";
        YARN_GLOBAL_FOLDER = "${home}/.local/share/yarn/global";
      };
      home.sessionPath = [
        "${home}/.npm-global/bin"
        "${home}/.local/share/pnpm"
        "${home}/.yarn/bin"
      ];

      home.file.".local/share/debuggers/dapDebugServer.js".source =
        "${js-debug}/lib/js-debug/src/dapDebugServer.js";

      home.packages = with pkgs; [
        nodejs_26
        pnpm
        vscode-langservers-extracted
        js-debug

        stripe-cli
      ];
    };
}
