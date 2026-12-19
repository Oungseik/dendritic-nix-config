{ inputs, self, ... }:
{
  flake.nixosConfigurations.ramannadesa = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.ramannadesa
      self.nixosModules.sharedHost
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
      networking.firewall.interfaces.wlo1.allowedTCPPorts = [ 22 ];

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
      # Replace everything below with the generated module's attributes, not its outer function.
      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      fileSystems."/" = {
        fsType = "auto";
        device = throw "ramannadesa: replace the placeholder in modules/hosts/ramannadesa.nix with the VivoBook's generated hardware configuration";
      };
    };
}
