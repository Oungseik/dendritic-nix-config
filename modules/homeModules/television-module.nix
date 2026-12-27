{ self, ... }:
{
  flake.homeModules.television =
    { pkgs, lib, ... }:
    let
      access = pkgs.writeShellApplication {
        name = "tv-access";
        text = ''
          if [[ $(< /proc/sys/kernel/hostname) != suvannabhumi ]]; then
            echo 'Access controls are only available on suvannabhumi.' >&2
            exit 1
          fi

          lan=avahi-daemon.service
          remote=cloudflared-suvannabhumi.service
          status() {
            for unit in sshd.service "$lan" "$remote"; do
              printf '%-26s %s\n' "''${unit%.service}" "$(systemctl is-active "$unit")"
            done
          }

          start=()
          stop=()
          case "$*" in
            status) status; exit ;;
            'Start Local Access')  start=("$lan"); stop=("$remote") ;;
            'Start Remote Access') start=("$remote"); stop=("$lan" avahi-daemon.socket) ;;
            'Start Both')          start=("$lan" "$remote") ;;
            'Stop All')            stop=("$remote" "$lan" sshd.service avahi-daemon.socket) ;;
            *) echo 'Select one access mode.' >&2; exit 1 ;;
          esac

          # A resumed tmux pane may not have the current SSH environment.
          if [[ "''${stop[*]}" == *"$remote"* ]] && systemctl is-active --quiet "$remote"; then
            read -r -p 'Stop the Cloudflare tunnel and disconnect remote SSH sessions? [y/N] ' answer
            [[ $answer == [yY] ]] || exit 0
          fi

          if (( ''${#start[@]} )); then
            sudo -v
            new=()
            for unit in "''${start[@]}"; do
              state=$(systemctl show --value -p ActiveState "$unit")
              case "$state" in
                inactive|failed) new+=("$unit") ;;
              esac
            done

            # Cancel pending retries too. systemd releases unneeded dependencies.
            rollback() {
              if (( ''${#new[@]} )); then
                sudo systemctl stop "''${new[@]}"
              fi
              status
            }
            trap rollback EXIT
            sudo systemctl start "''${start[@]}"
            # A missing token skips the unit without failing systemctl start.
            for unit in "''${start[@]}" sshd.service; do
              if ! systemctl is-active --quiet "$unit"; then
                echo "$unit did not start. Check systemctl status $unit." >&2
                exit 1
              fi
            done
            trap - EXIT
          fi
          if (( ''${#stop[@]} )); then
            sudo systemctl stop "''${stop[@]}"
          fi
          status
        '';
      };
    in
    {
      programs.television = {
        enable = true;
        package = self.packages.${pkgs.stdenv.hostPlatform.system}.television;
        channels.access = {
          metadata = {
            name = "access";
            description = "Select SSH access on suvannabhumi";
            requirements = [
              "systemctl"
              "sudo"
            ];
          };
          source.command = "printf '%s\\n' 'Start Local Access' 'Start Remote Access' 'Start Both' 'Stop All'";
          ui.preview_panel.header = "Current service status";
          preview.command = "${lib.getExe access} status";
          keybindings.enter = "actions:apply";
          actions.apply = {
            command = "${lib.getExe access} {}";
            mode = "execute";
          };
        };
      };
    };
}
