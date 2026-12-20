{ inputs, self, ... }:
{
  flake.nixosConfigurations.ramannadesa = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.ramannadesa
      self.nixosModules.sharedHost
      self.nixosModules.kernelModuleCertificates
      self.nixosModules.desktop
      self.nixosModules.sddm
      self.nixosModules.hyprland
      self.nixosModules.throne
    ];
  };

  flake.nixosModules.ramannadesa =
    {
      config,
      pkgs,
      lib,
      modulesPath,
      ...
    }:
    {
      networking.hostName = "ramannadesa";
      networking.networkmanager.enable = true;
      networking.networkmanager.wifi.powersave = false;
      networking.firewall.interfaces.wlo1.allowedTCPPorts = [ 22 ];

      boot.kernelPackages = pkgs.linuxPackages_latest;
      boot.kernelParams = [ "intel_iommu=on" ];

      users.users.chan = {
        isNormalUser = true;
        shell = pkgs.zsh;
        extraGroups = [
          "networkmanager"
          "wheel"
          "i2c"
        ];
      };

      # Confirm against the first NixOS installation release on the VivoBook.
      system.stateVersion = "27.05";

      # ---- BEGIN hardware-configuration.nix ----
      imports = [
        (modulesPath + "/installer/scan/not-detected.nix")
      ];

      boot.initrd.availableKernelModules = [
        "vmd"
        "xhci_pci"
        "nvme"
        "usb_storage"
        "sd_mod"
      ];
      boot.initrd.kernelModules = [ ];
      boot.kernelModules = [ "kvm-intel" ];
      boot.extraModulePackages = [ ];

      fileSystems."/" = {
        device = "/dev/disk/by-uuid/ddfbd658-7c44-4f54-bfc9-dee0f632dac5";
        fsType = "ext4";
      };

      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/CA1B-6261";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };

      swapDevices = [
        { device = "/dev/disk/by-uuid/5dfe48e1-2d66-418b-9cd4-b2e4b7ec89a6"; }
      ];

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
