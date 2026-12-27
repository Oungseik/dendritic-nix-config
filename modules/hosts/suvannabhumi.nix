{ inputs, self, ... }:
{
  flake.nixosConfigurations.suvannabhumi = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.suvannabhumi
      self.nixosModules.sharedHost
      self.nixosModules.kernelModuleCertificates
      self.nixosModules.desktop
      self.nixosModules.bluetoothOnDemand
      self.nixosModules.sddmWayland
      self.nixosModules.niri
      self.nixosModules.gaming
      self.nixosModules.networking
      self.nixosModules.vpn
    ];
  };

  flake.nixosModules.suvannabhumi =
    {
      config,
      pkgs,
      lib,
      modulesPath,
      ...
    }:
    let
      tunnelToken = "${config.users.users.oung.home}/.config/cloudflared/suvannabhumi.token";
    in
    {
      system.stateVersion = "27.05";
      networking.hostName = "suvannabhumi";
      networking.firewall.interfaces.wlp194s0 = {
        allowedTCPPorts = [ 22 ];
        allowedUDPPorts = [ 5353 ];
      };

      # Only the two manually started access routes need the SSH listener.
      systemd.services.sshd = {
        wantedBy = lib.mkForce [ ];
        unitConfig.StopWhenUnneeded = true;
      };

      # Avahi requires its socket. Do not leave it available for reactivation.
      systemd.sockets.avahi-daemon = {
        wantedBy = lib.mkForce [ ];
        unitConfig.StopWhenUnneeded = true;
      };
      systemd.services.avahi-daemon = {
        wantedBy = lib.mkForce [ ];
        requires = [ "sshd.service" ];
        after = [ "sshd.service" ];
      };

      # Advertise suvannabhumi.local on Wi-Fi, not on VPN or container interfaces.
      services.avahi = {
        enable = true;
        openFirewall = false;
        settings = {
          server.allow-interfaces = [ "wlp194s0" ];
          publish = {
            disable-publishing = false;
            publish-addresses = true;
          };
        };
      };

      # A separate loopback destination keeps tunnel authentication independent of Wi-Fi.
      services.openssh.extraConfig = ''
        Match LocalAddress 127.0.0.2
          AllowUsers oung
          AuthenticationMethods publickey
          PasswordAuthentication no
          AllowTcpForwarding local
      '';

      # Cloudflare manages the ingress rules; only the connector token lives here.
      systemd.services.cloudflared-suvannabhumi = {
        description = "Cloudflare Tunnel for SSH to suvannabhumi";
        requires = [ "sshd.service" ];
        after = [
          "network-online.target"
          "sshd.service"
        ];
        wants = [ "network-online.target" ];
        unitConfig.ConditionFileNotEmpty = tunnelToken;
        serviceConfig = {
          # cloudflared sends READY=1 after its first tunnel connection.
          Type = "notify";
          TimeoutStartSec = "30s";
          DynamicUser = true;
          ProtectHome = true;
          LoadCredential = "token:${tunnelToken}";
          ExecStart = "${pkgs.cloudflared}/bin/cloudflared tunnel --no-autoupdate run --token-file %d/token";
          Restart = "always";
          RestartSec = "10s";
        };
      };

      services.logind.settings.Login.HandleLidSwitchExternalPower = "ignore";

      # Enable only the Bluetooth ISO socket required by LE Audio.
      hardware.bluetooth.settings.General.KernelExperimental = "6fbaf188-05e0-496a-9885-d6ddfdb4e03e";

      services.udev.extraHwdb = ''
        battery:BAT0:*:dmi:*:pvrThinkPadE16Gen4:*
         CHARGE_LIMIT=75,80
      '';

      boot.kernelPackages = pkgs.linuxPackages_latest;
      environment.systemPackages = [
        pkgs.ghostty.terminfo
        pkgs.lm_sensors
      ];

      users.users.oung = {
        isNormalUser = true;
        description = "Oung Seik Nyan";
        shell = pkgs.zsh;
        extraGroups = [
          "networkmanager"
          "wheel"
          "docker"
          "i2c"
        ];
      };

      # ---- BEGIN hardware-configuration.nix ----
      imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

      boot.initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "thunderbolt"
        "usb_storage"
        "sd_mod"
      ];
      boot.initrd.kernelModules = [ ];
      boot.kernelModules = [ "kvm-amd" ];
      boot.extraModulePackages = [ ];

      fileSystems."/" = {
        device = "/dev/disk/by-uuid/9f59595c-fb70-4fb3-b653-f56094feeb74";
        fsType = "ext4";
      };

      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/C1A0-D4A5";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };

      swapDevices = [ { device = "/dev/disk/by-uuid/98fb9b75-a66c-4272-94a9-f9a91bd3ffde"; } ];

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
