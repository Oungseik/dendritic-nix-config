{ ... }:
{
  flake.homeModules.sshPorts =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      # Apple's SSH understands Keychain settings in the user's private config.
      ssh = if pkgs.stdenv.hostPlatform.isDarwin then "/usr/bin/ssh" else lib.getExe' pkgs.openssh "ssh";
      sshPorts = pkgs.writeShellApplication {
        name = "ssh-ports";
        text = ''
          usage() {
            echo 'Usage: ssh-ports [DESTINATION] LOCAL[:REMOTE] ...'
            echo 'Example: ssh-ports user@host 4000 5001:5000'
            echo 'Omit DESTINATION when SSH_PORTS_DEFAULT_HOST is set.'
            echo 'Connect to 127.0.0.1:LOCAL. Press Ctrl+C to stop these forwards.'
          }
          if [[ ''${1:-} == --help || ''${1:-} == -h ]]; then
            usage
            exit 0
          fi

          is_destination() {
            if [[ $1 != *:* ]]; then
              [[ ! $1 =~ ^[0-9]+$ ]]
            else
              # Reserve colon forms for port validation unless they look like IPv6:
              # compressed, eight groups, or six groups with a dotted IPv4 tail.
              local colons=''${1//[^:]/}
              [[ $1 == *::* || ''${#colons} == 7 || ( ''${#colons} == 6 && $1 == *.* ) ]]
            fi
          }

          host=''${SSH_PORTS_DEFAULT_HOST:-}
          if (( $# )) && is_destination "$1"; then
            host=$1
            shift
          fi
          if (( $# == 0 )) || [[ -z $host || $host == -* || $host == *[[:space:]]* ]]; then
            usage >&2
            exit 2
          fi

          valid_port() {
            [[ $1 =~ ^[0-9]{1,5}$ ]] && (( 10#$1 >= 1 && 10#$1 <= 65535 ))
          }
          forwards=()
          for spec in "$@"; do
            local_port=''${spec%%:*}
            remote_port=''${spec#*:}
            if ! valid_port "$local_port" || ! valid_port "$remote_port"; then
              echo "Invalid port '$spec': use PORT or LOCAL:REMOTE (1-65535)." >&2
              exit 2
            fi
            forwards+=(-L "127.0.0.1:$local_port:localhost:$remote_port")
          done

          # Keep the forwards on their own connection so Ctrl+C releases them.
          exec ${ssh} -N -S none -o ExitOnForwardFailure=yes "''${forwards[@]}" -- "$host"
        '';
      };
      shortcut =
        name: host:
        pkgs.writeShellApplication {
          inherit name;
          runtimeInputs = [ sshPorts ];
          text = ''exec ssh-ports ${lib.escapeShellArg host} "$@"'';
        };
    in
    {
      options.sshPortShortcuts = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        description = "Extra forwarding command names mapped to SSH destinations.";
      };

      config.home.packages = [ sshPorts ] ++ lib.mapAttrsToList shortcut config.sshPortShortcuts;
    };
}
