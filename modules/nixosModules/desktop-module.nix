{ ... }: {
  flake.nixosModules.desktop = { pkgs, ... }: {

    services = {
      gvfs.enable = true;
      tumbler.enable = true;
      udisks2.enable = true;
      upower.enable = true;
    };

    hardware.bluetooth = {
      enable = true;
      settings.General.Experimental = true;
    };
    services.blueman.enable = true;

    services.gnome.gnome-keyring.enable = true;
    security.pam.services.login.enableGnomeKeyring = true;

    hardware.i2c.enable = true;

    security.polkit.enable = true;
    security.rtkit.enable = true;
    services.pulseaudio.enable = false;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    programs = {
      ssh = {
        enableAskPassword = false;
        askPassword = "systemd-ask-password";
      };

      gdk-pixbuf.modulePackages = [ pkgs.librsvg ];
      seahorse.enable = true;
      thunar.enable = true;
    };

    environment.systemPackages = [ pkgs.home-manager ];
  };

  flake.nixosModules.bluetoothOnDemand = { lib, ... }: {
    hardware.bluetooth.powerOnBoot = false;
    # Keep D-Bus activation available without starting BlueZ for the adapter.
    systemd.services.bluetooth.wantedBy = lib.mkForce [ ];

    # Keep Blueman available without launching its applet at login.
    environment.etc."xdg/autostart/blueman.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Blueman Applet
      Hidden=true
    '';
  };
}
