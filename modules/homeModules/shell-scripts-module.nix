{ ... }:
{
  flake.homeModules.shellScripts =
    { pkgs, ... }:
    let
      qrScan = pkgs.writeShellApplication {
        name = "qr-scan";
        runtimeInputs = with pkgs; [
          grim
          slurp
          wl-clipboard
          zbar
        ];
        text = ''
          region=$(slurp) || exit 0

          content=$(grim -g "$region" - | zbarimg -q --raw -) || exit 1

          printf '%s\n' "$content"
          printf '%s' "$content" | wl-copy
        '';
      };
    in
    {
      home.packages = [ qrScan ];

      xdg.desktopEntries.qr-scan = {
        name = "QR Scan";
        comment = "Scan a QR code on screen and copy its contents to the clipboard";
        exec = "${qrScan}/bin/qr-scan";
        icon = "qrcode";
        categories = [ "Utility" ];
        terminal = false;
      };
    };
}
