{ lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") {
        opencode-desktop = pkgs.appimageTools.wrapType2 (finalAttrs: {
          pname = "opencode-desktop";
          version = "2.6.7";

          src = pkgs.fetchurl {
            url = "https://github.com/anomalyco/opencode/releases/download/v${finalAttrs.version}/opencode-desktop-linux-x86_64.AppImage";
            hash = "sha256-+0EHrwCnQ5kCj488EudHABxYl8akDboIqHfA/ZaidsI=";
          };

          extraInstallCommands = ''
            desktop=ai.opencode.desktop.desktop
            install -Dm644 ${finalAttrs.contents}/$desktop "$out/share/applications/$desktop"
            substituteInPlace "$out/share/applications/$desktop" \
              --replace-fail 'Exec=opencode %u' 'Exec=opencode-desktop %u'
            cp -r ${finalAttrs.contents}/usr/share/icons "$out/share/"
          '';

          meta = {
            description = "OpenCode desktop client with its bundled CLI";
            homepage = "https://github.com/anomalyco/opencode";
            license = lib.licenses.mit;
            mainProgram = "opencode-desktop";
            platforms = [ "x86_64-linux" ];
            sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
          };
        });
      };
    };
}
