{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages.vscode-js-debug = pkgs.stdenvNoCC.mkDerivation rec {
        pname = "vscode-js-debug";
        version = "1.151.0";

        src = pkgs.fetchurl {
          url = "https://github.com/microsoft/vscode-js-debug/releases/download/v${version}/js-debug-dap-v${version}.tar.gz";
          hash = "sha256-4Qb0uT4oJAptAlh3CcmyQ7hm8PpKLbP8RNbn9pvvJ9Q=";
        };

        nativeBuildInputs = [ pkgs.makeWrapper ];
        dontBuild = true;

        installPhase = ''
          runHook preInstall
          mkdir -p "$out/lib/js-debug"
          cp -r src resources package.nls.json LICENSE "$out/lib/js-debug/"
          makeWrapper ${pkgs.nodejs}/bin/node "$out/bin/js-debug" \
            --add-flags "$out/lib/js-debug/src/dapDebugServer.js"
          runHook postInstall
        '';

        doInstallCheck = true;
        installCheckPhase = ''
          runHook preInstallCheck
          "$out/bin/js-debug" --help | grep -F "Usage: dapDebugServer.js"
          runHook postInstallCheck
        '';

        meta = {
          description = "Standalone JavaScript debug adapter for Node.js and browsers";
          homepage = "https://github.com/microsoft/vscode-js-debug";
          license = pkgs.lib.licenses.mit;
          mainProgram = "js-debug";
          platforms = pkgs.nodejs.meta.platforms;
        };
      };
    };
}
