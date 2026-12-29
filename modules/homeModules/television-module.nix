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

          ssh=sshd.service
          lan=avahi-daemon.service
          remote=cloudflared-suvannabhumi.service
          status() {
            for unit in "$ssh" "$lan" "$remote"; do
              printf '%-26s %s\n' "''${unit%.service}" "$(systemctl is-active "$unit")"
            done
          }

          confirm() {
            local answer
            read -r -p "$1 [y/N] " answer
            [[ $answer == [yY] ]] || exit 0
          }

          start=()
          stop=()
          toggle() {
            local state
            state=$(systemctl show --value -p ActiveState "$1")
            case "$state" in
              inactive|failed) start=("$1") ;;
              *) stop=("$@") ;;
            esac
          }

          case "$*" in
            preview)
              status
              if ! systemctl is-active --quiet "$ssh"; then
                printf '\nSSH is off.\n'
                echo 'Avahi and Cloudflare need SSH.'
                echo 'You can start SSH when prompted.'
              fi
              exit 0 ;;
            'Open All')          start=("$lan" "$remote") ;;
            'Stop All')          stop=("$remote" "$lan" "$ssh" avahi-daemon.socket) ;;
            'Toggle Avahi')      toggle "$lan" avahi-daemon.socket ;;
            'Toggle Cloudflare') toggle "$remote" ;;
            *) echo 'Select one access action.' >&2; exit 1 ;;
          esac

          # A resumed tmux pane may not have the current SSH environment.
          if [[ "''${stop[*]}" == *"$remote"* ]] && systemctl is-active --quiet "$remote"; then
            confirm 'Stop the Cloudflare tunnel and disconnect remote SSH sessions?'
          fi

          if (( ''${#start[@]} )); then
            if ! systemctl is-active --quiet "$ssh"; then
              confirm 'This route needs SSH, which is off. Start SSH too?'
            fi
            sudo -v
            # A skipped tunnel can leave a newly started SSH listener running.
            new=()
            for unit in "''${start[@]}" "$ssh"; do
              state=$(systemctl show --value -p ActiveState "$unit")
              case "$state" in
                inactive|failed) new+=("$unit") ;;
              esac
            done

            # Cancel pending retries too, without stopping pre-existing services.
            rollback() {
              if (( ''${#new[@]} )); then
                sudo systemctl stop "''${new[@]}"
              fi
              status
            }
            trap rollback EXIT
            sudo systemctl start "''${start[@]}"
            # A missing token skips the unit without failing systemctl start.
            for unit in "''${start[@]}" "$ssh"; do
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
            description = "Manage SSH access on suvannabhumi";
            requirements = [
              "systemctl"
              "sudo"
            ];
          };
          source = {
            command = "printf '%s\\n' 'Open All' 'Stop All' 'Toggle Avahi' 'Toggle Cloudflare'";
            no_sort = true;
          };
          ui.preview_panel.header = "Current service status";
          preview = {
            command = "${lib.getExe access} preview";
            cache = false;
          };
          keybindings.enter = "actions:apply";
          actions.apply = {
            command = "${lib.getExe access} {}";
            mode = "execute";
          };
        };
      };
    };
}
