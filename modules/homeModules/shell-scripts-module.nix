{ ... }:
{
  flake.homeModules.shellScripts =
    { pkgs, ... }:
    let
      launchRmpc = pkgs.writeShellApplication {
        name = "launch-rmpc";
        runtimeInputs = with pkgs; [
          jq
          kitty
          niri
          rmpc
        ];
        text = ''
          id=$(niri msg --json windows | jq -r 'first(.[] | select(.app_id == "rmpc") | .id) // empty')
          [[ -z $id ]] || exec niri msg action focus-window --id "$id"

          exec kitty --class rmpc -e rmpc
        '';
      };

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
      home.packages = [
        launchRmpc
        qrScan
      ];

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
