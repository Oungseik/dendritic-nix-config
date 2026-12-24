{ inputs, self, ... }:
{
  flake.nixosConfigurations.suvannabhumi = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.suvannabhumi
      self.nixosModules.sharedHost
      self.nixosModules.kernelModuleCertificates
      self.nixosModules.desktop
      self.nixosModules.sddm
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
    {
      system.stateVersion = "27.05";
      networking.hostName = "suvannabhumi";
      networking.firewall.interfaces.wlp194s0.allowedTCPPorts = [ 22 ];

      # Enable only the Bluetooth ISO socket required by LE Audio.
      hardware.bluetooth.settings.General.KernelExperimental = "6fbaf188-05e0-496a-9885-d6ddfdb4e03e";

      services.udev.extraHwdb = ''
        battery:BAT0:*:dmi:*:pvrThinkPadE16Gen4:*
         CHARGE_LIMIT=75,80
      '';

      boot.kernelPackages = pkgs.linuxPackages_latest;
      environment.systemPackages = [ pkgs.lm_sensors ];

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
