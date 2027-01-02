{ ... }:
{
  flake.homeModules.music =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.services.mpd.network) listenAddress port;
      music = pkgs.writeShellApplication {
        name = "music";
        runtimeInputs = [ pkgs.systemd ];
        text = ''
          case "$*" in
            start|stop) systemctl --user "$1" mpd.service mpd-mpris.service ;;
            *) echo 'Usage: music {start|stop}' >&2; exit 2 ;;
          esac
        '';
      };
    in
    {
      services.mpd = {
        enable = true;
        network.startWhenNeeded = false;
        musicDirectory = "${config.home.homeDirectory}/Music";
        extraConfig = ''
          audio_output {
            type "pulse"
            name "PipeWire Pulse"
          }
        '';
      };
      services.mpd-mpris = {
        enable = true;
        settings = {
          host = listenAddress;
          inherit port;
        };
      };

      systemd.user.services = {
        mpd.Install.WantedBy = lib.mkForce [ ];
        mpd-mpris = {
          Install.WantedBy = lib.mkForce [ ];
          Unit = {
            After = [ "mpd.service" ];
            BindsTo = [ "mpd.service" ];
          };
        };
      };

      programs.rmpc = {
        enable = true;
        config = ''(address: "${listenAddress}:${toString port}")'';
      };

      home.packages = [ music ];
    };
}
