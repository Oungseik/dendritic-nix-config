{ inputs, self, ... }:
{

  flake.nixosConfigurations.hongsawatoi = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.hongsawatoi
      self.nixosModules.sharedHost
      self.nixosModules.kernelModuleCertificates
      self.nixosModules.desktop
      self.nixosModules.sddm
      # self.nixosModules.gdm
      # self.nixosModules.hyprland
      self.nixosModules.niri
      self.nixosModules.gaming
      # self.nixosModules.waydroid
      self.nixosModules.networking
      self.nixosModules.vpn
    ];
  };

  flake.nixosModules.hongsawatoi =
    {
      config,
      pkgs,
      lib,
      modulesPath,
      ...
    }:
    {
      system.stateVersion = "27.05";
      networking.hostName = "hongsawatoi";
      networking.firewall.interfaces.wlp1s0.allowedTCPPorts = [ 22 ];

      # msi-ec sets the start threshold ten points below the stop threshold.
      services.udev.extraHwdb = ''
        battery:BAT1:*:dmi:*:pnModern15A5M:*
         CHARGE_LIMIT=70,80
      '';

      boot.kernelPackages = pkgs.linuxPackages_latest;
      # Nixpkgs skips the certificate when a driver replaces an in-tree module.
      boot.extraModuleCertificates = [ "updates/msi-ec.ko.cer" ];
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

      fileSystems."/home/oung/extra-storage" = {
        device = "/dev/disk/by-uuid/eb8fb263-fa19-4de5-8b05-ec034f3a3857";
        fsType = "ext4";
        options = [
          "defaults"
          "nofail"
        ];
      };

      # ---- BEGIN hardware-configuration.nix ----
      # Preserve the external MSI EC driver when regenerating this block.

      imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

      boot.initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "usb_storage"
        "sd_mod"
        "rtsx_pci_sdmmc"
      ];
      boot.initrd.kernelModules = [ ];
      # The in-tree driver does not recognize EC firmware 155LEMS1.106.
      boot.kernelModules = [
        "kvm-amd"
        "msi-ec"
      ];
      boot.extraModulePackages = [ config.boot.kernelPackages.msi-ec ];

      fileSystems."/" = {
        device = "/dev/disk/by-uuid/8b220869-87c5-4afe-8e4d-817bb0f93c67";
        fsType = "ext4";
      };

      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/02F3-D5E2";
        fsType = "vfat";
        options = [
          "fmask=0022"
          "dmask=0022"
        ];
      };

      swapDevices = [ { device = "/dev/disk/by-uuid/4cb4a67d-7b77-4f39-ad1e-f256e347696d"; } ];

      # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
      # (the default) this is the recommended approach. When using systemd-networkd it's
      # still possible to use this option, but it's recommended to use it in conjunction
      # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
      networking.useDHCP = lib.mkDefault true;
      # networking.interfaces.wlp1s0.useDHCP = lib.mkDefault true;

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
