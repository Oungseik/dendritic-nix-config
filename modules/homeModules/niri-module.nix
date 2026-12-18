{ ... }:
{
  flake.homeModules.niri =
    { pkgs, ... }:
    {
      wayland.windowManager.niri = {
        enable = true;
        systemd.enable = false;
        xwaylandSatellitePackage = null;
        portalPackage = null;

        settings = {
          "screenshot-path" = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
          "prefer-no-csd" = { };

          output = {
            _args = [ "eDP-1" ];
            position._props = {
              x = 0;
              y = 0;
            };
          };

          input = {
            "focus-follows-mouse"._props."max-scroll-amount" = "0%";
            keyboard = {
              xkb = {
                layout = "us,mm";
                options = "grp:win_space_toggle,compose:ralt";
              };
              numlock = false;
            };
            touchpad = {
              "natural-scroll" = { };
              dwt = { };
              tap = { };
            };
          };

          "hotkey-overlay"."skip-at-startup" = { };
          "recent-windows".binds = { };

          binds = {
            "Mod+Shift+Slash"."show-hotkey-overlay" = { };

            "Mod+Return" = {
              _props."hotkey-overlay-title" = "Open terminal: kitty";
              spawn = [ "kitty" ];
            };
            "Mod+T" = {
              _props."hotkey-overlay-title" = "Open terminal: kitty";
              spawn = [ "kitty" ];
            };
            "Mod+P" = {
              _props."hotkey-overlay-title" = "Toggle launcher";
              spawn = [
                "noctalia"
                "msg"
                "panel-toggle"
                "launcher"
              ];
            };
            "Mod+E" = {
              _props."hotkey-overlay-title" = "Open file manager: yazi";
              spawn = [
                "sh"
                "-c"
                "kitty -e yazi"
              ];
            };
            "Mod+N" = {
              _props."hotkey-overlay-title" = "Open Neovide";
              spawn = [ "neovide" ];
            };
            "Mod+Shift+M" = {
              _props."hotkey-overlay-title" = "Toggle music player: rmpc";
              spawn = [ "launch-rmpc" ];
            };
            "Mod+Shift+Insert" = {
              _props."hotkey-overlay-title" = "Open password picker: television";
              spawn = [
                "kitty"
                "--class"
                "tv-pass"
                "-o"
                "close_on_child_death=yes"
                "-e"
                "tv"
                "pass"
              ];
            };

            "XF86AudioRaiseVolume" = {
              _props."allow-when-locked" = true;
              spawn = [
                "noctalia"
                "msg"
                "volume-up"
              ];
            };
            "XF86AudioLowerVolume" = {
              _props."allow-when-locked" = true;
              spawn = [
                "noctalia"
                "msg"
                "volume-down"
              ];
            };
            "XF86AudioMute" = {
              _props."allow-when-locked" = true;
              spawn = [
                "noctalia"
                "msg"
                "volume-mute"
              ];
            };
            "XF86AudioMicMute" = {
              _props."allow-when-locked" = true;
              spawn = [
                "noctalia"
                "msg"
                "mic-mute"
              ];
            };
            "XF86MonBrightnessUp" = {
              _props."allow-when-locked" = true;
              spawn = [
                "noctalia"
                "msg"
                "brightness-up"
              ];
            };
            "XF86MonBrightnessDown" = {
              _props."allow-when-locked" = true;
              spawn = [
                "noctalia"
                "msg"
                "brightness-down"
              ];
            };

            "Mod+O" = {
              _props.repeat = false;
              "toggle-overview" = { };
            };
            "Mod+Shift+Q"."close-window" = { };

            "Mod+H"."focus-column-left" = { };
            "Mod+J"."focus-window-down" = { };
            "Mod+K"."focus-window-up" = { };
            "Mod+L"."focus-column-right" = { };

            "Mod+Shift+H"."move-column-left" = { };
            "Mod+Shift+J"."move-window-down" = { };
            "Mod+Shift+K"."move-window-up" = { };
            "Mod+Shift+L"."move-column-right" = { };

            "Mod+Home"."focus-column-first" = { };
            "Mod+End"."focus-column-last" = { };
            "Mod+Shift+Home"."move-column-to-first" = { };
            "Mod+Shift+End"."move-column-to-last" = { };

            "Mod+Ctrl+H"."focus-monitor-left" = { };
            "Mod+Ctrl+J"."focus-monitor-down" = { };
            "Mod+Ctrl+K"."focus-monitor-up" = { };
            "Mod+Ctrl+L"."focus-monitor-right" = { };

            "Mod+Alt+H"."move-window-to-monitor-left" = { };
            "Mod+Alt+L"."move-window-to-monitor-right" = { };

            "Mod+Shift+Ctrl+H"."move-workspace-to-monitor-left" = { };
            "Mod+Shift+Ctrl+L"."move-workspace-to-monitor-right" = { };

            "Mod+U"."focus-workspace-down" = { };
            "Mod+I"."focus-workspace-up" = { };

            "Mod+Ctrl+U"."move-column-to-workspace-down" = { };
            "Mod+Ctrl+I"."move-column-to-workspace-up" = { };

            "Mod+Shift+U"."move-workspace-down" = { };
            "Mod+Shift+I"."move-workspace-up" = { };

            "Mod+WheelScrollDown" = {
              _props."cooldown-ms" = 150;
              "focus-workspace-down" = { };
            };
            "Mod+WheelScrollUp" = {
              _props."cooldown-ms" = 150;
              "focus-workspace-up" = { };
            };
            "Mod+Ctrl+WheelScrollDown" = {
              _props."cooldown-ms" = 150;
              "move-column-to-workspace-down" = { };
            };
            "Mod+Ctrl+WheelScrollUp" = {
              _props."cooldown-ms" = 150;
              "move-column-to-workspace-up" = { };
            };
            "Mod+WheelScrollRight"."focus-column-right" = { };
            "Mod+WheelScrollLeft"."focus-column-left" = { };
            "Mod+Ctrl+WheelScrollRight"."move-column-right" = { };
            "Mod+Ctrl+WheelScrollLeft"."move-column-left" = { };
            "Mod+Shift+WheelScrollDown"."focus-column-right" = { };
            "Mod+Shift+WheelScrollUp"."focus-column-left" = { };
            "Mod+Ctrl+Shift+WheelScrollDown"."move-column-right" = { };
            "Mod+Ctrl+Shift+WheelScrollUp"."move-column-left" = { };

            "Mod+1"."focus-workspace" = 1;
            "Mod+2"."focus-workspace" = 2;
            "Mod+3"."focus-workspace" = 3;
            "Mod+4"."focus-workspace" = 4;
            "Mod+5"."focus-workspace" = 5;
            "Mod+6"."focus-workspace" = 6;
            "Mod+7"."focus-workspace" = 7;
            "Mod+8"."focus-workspace" = 8;
            "Mod+9"."focus-workspace" = 9;
            "Mod+A"."focus-workspace" = "stash";
            "Mod+S"."focus-workspace" = "stash";

            "Mod+Shift+1"."move-column-to-workspace" = 1;
            "Mod+Shift+2"."move-column-to-workspace" = 2;
            "Mod+Shift+3"."move-column-to-workspace" = 3;
            "Mod+Shift+4"."move-column-to-workspace" = 4;
            "Mod+Shift+5"."move-column-to-workspace" = 5;
            "Mod+Shift+6"."move-column-to-workspace" = 6;
            "Mod+Shift+7"."move-column-to-workspace" = 7;
            "Mod+Shift+8"."move-column-to-workspace" = 8;
            "Mod+Shift+9"."move-column-to-workspace" = 9;
            "Mod+Shift+A"."move-column-to-workspace" = "stash";
            "Mod+Shift+S"."move-column-to-workspace" = "stash";

            "Mod+Tab"."focus-column-right-or-first" = { };
            "Mod+Shift+Tab"."focus-workspace-previous" = { };

            "Mod+BracketLeft"."consume-or-expel-window-left" = { };
            "Mod+BracketRight"."consume-or-expel-window-right" = { };
            "Mod+Comma"."consume-window-into-column" = { };
            "Mod+Period"."expel-window-from-column" = { };
            "Mod+R"."switch-preset-column-width" = { };
            "Mod+Shift+R"."switch-preset-window-height" = { };
            "Mod+Ctrl+R"."reset-window-height" = { };
            "Mod+F"."maximize-column" = { };
            "Mod+Shift+F"."fullscreen-window" = { };
            "Mod+Ctrl+F"."expand-column-to-available-width" = { };
            "Mod+C"."center-column" = { };
            "Mod+Ctrl+C"."center-visible-columns" = { };
            "Mod+Minus"."set-column-width" = "-10%";
            "Mod+Equal"."set-column-width" = "+10%";
            "Mod+Shift+Minus"."set-window-height" = "-10%";
            "Mod+Shift+Equal"."set-window-height" = "+10%";
            "Mod+V"."toggle-window-floating" = { };
            "Mod+Shift+V"."switch-focus-between-floating-and-tiling" = { };
            "Mod+W"."toggle-column-tabbed-display" = { };

            Print = {
              spawn = [
                "noctalia"
                "msg"
                "screenshot-region"
              ];
            };
            "Ctrl+Print" = {
              spawn = [
                "noctalia"
                "msg"
                "screenshot-fullscreen"
              ];
            };
            "Alt+Print"."screenshot-window" = { };

            "Mod+Shift+Delete" = {
              _props."hotkey-overlay-title" = "Lock screen";
              spawn = [
                "noctalia"
                "msg"
                "session"
                "lock"
              ];
            };
            "Mod+Escape" = {
              _props."allow-inhibiting" = false;
              "toggle-keyboard-shortcuts-inhibit" = { };
            };
            "Mod+Shift+E".quit = { };
            "Mod+Shift+X".quit = { };
            "Ctrl+Alt+Delete".quit = { };
            "Mod+Shift+P" = {
              spawn = [
                "noctalia"
                "msg"
                "dpms-off"
              ];
            };
          };

          layout = {
            gaps = 8;
            "center-focused-column" = "never";
            "preset-column-widths"._children = [
              { proportion = 0.4; }
              { proportion = 0.6; }
              { proportion = 1.0; }
            ];
            "default-column-width".proportion = 1.0;
            "focus-ring" = {
              width = 3;
              "active-color" = "#74c7ec";
              "inactive-color" = "#505050";
              "active-gradient"._props = {
                from = "#80c8ff";
                to = "#c7ff7f";
                angle = 45;
              };
            };
            border = {
              off = { };
              width = 3;
              "urgent-color" = "#9b0000";
              "active-gradient"._props = {
                from = "#f38ba8";
                to = "#f9e2af";
                angle = 45;
                "relative-to" = "workspace-view";
              };
              "inactive-gradient"._props = {
                from = "#585b70";
                to = "#7f849c";
                angle = 45;
                "relative-to" = "workspace-view";
              };
            };
          };

          _children = [
            { "spawn-at-startup"._args = [ "noctalia" ]; }
            {
              workspace = {
                _args = [ "codespace" ];
                "open-on-output" = "HDMI-A-1";
              };
            }
            {
              workspace = {
                _args = [ "browser" ];
                "open-on-output" = "HDMI-A-1";
              };
            }
            {
              workspace = {
                _args = [ "communication" ];
                "open-on-output" = "HDMI-A-1";
              };
            }
            {
              workspace = {
                _args = [ "stash" ];
                "open-on-output" = "HDMI-A-1";
              };
            }
            {
              "window-rule" = {
                match._props = {
                  "app-id" = "^(discord|slack)$";
                };
                "open-on-workspace" = "communication";
              };
            }
            {
              "window-rule" = {
                match._props."app-id" = "^rmpc$";
                "open-floating" = true;
                "default-column-width".proportion = 0.6;
                "default-window-height".proportion = 0.8;
              };
            }
            {
              "window-rule" = {
                match._props."app-id" = "^tv-pass$";
                "open-floating" = true;
                "default-column-width".proportion = 0.6;
                "default-window-height".proportion = 0.8;
              };
            }
            {
              # Playwright launches its own Chrome for Testing build, which reports
              # app-id "chromium-browser" and is left on the focused workspace.
              "window-rule" = {
                match._props."app-id" = "^google-chrome(-stable)?$";
                "open-on-workspace" = "browser";
              };
            }
            {
              "window-rule" = {
                match._props = {
                  "app-id" = "^google-chrome(-stable)?$";
                  title = "^Print$";
                };
                "open-floating" = true;
                "default-column-width".proportion = 0.7;
              };
            }
            {
              "window-rule" = {
                match._props = {
                  "app-id" = "^$";
                  title = ''^meet\.google\.com is sharing your screen\.$'';
                };
                "open-focused" = false;
                "default-floating-position"._props = {
                  x = -2000;
                  y = 2000;
                  "relative-to" = "top-left";
                };
                "focus-ring" = {
                  on = { };
                  width = 0;
                };
              };
            }
            {
              "window-rule" = {
                "geometry-corner-radius" = 4;
                "clip-to-geometry" = true;
              };
            }
          ];
        };
      };

      xdg.portal = {
        enable = true;
        config.niri = {
          default = [
            "gnome"
            "gtk"
          ];
          "org.freedesktop.impl.portal.Access" = "gtk";
          "org.freedesktop.impl.portal.Notification" = "gtk";
          "org.freedesktop.impl.portal.Secret" = "gnome-keyring";
        };
        extraPortals = with pkgs; [
          gnome-keyring
          xdg-desktop-portal-gnome
          xdg-desktop-portal-gtk
        ];
      };
    };
}
