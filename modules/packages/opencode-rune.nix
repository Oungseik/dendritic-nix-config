{ lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") {
        opencode-rune = pkgs.appimageTools.wrapType2 (finalAttrs: {
          pname = "opencode-rune";
          version = "0.0.0-dev-600";

          src = pkgs.fetchurl {
            url = "https://github.com/anomalyco/opencode-rune/releases/download/v${finalAttrs.version}/OpenCode-Rune-${finalAttrs.version}-linux-x64.AppImage";
            hash = "sha256-4nQ/RaWyC5/GY+m0qQH918IyWV+kT+IHku8vrX8lXsk=";
          };

          extraInstallCommands = ''
            install -Dm644 ${finalAttrs.contents}/opencode-rune.desktop "$out/share/applications/opencode-rune.desktop"
            cp -r ${finalAttrs.contents}/usr/share/icons "$out/share/"
          '';

          meta = {
            description = "Native OpenCode desktop client built with Rust and Rune";
            homepage = "https://github.com/anomalyco/opencode-rune";
            license = lib.licenses.mit;
            mainProgram = "opencode-rune";
            platforms = [ "x86_64-linux" ];
            sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
          };
        });
      };
    };
}
