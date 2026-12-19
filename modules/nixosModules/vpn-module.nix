{ self, ... }: {
  flake.nixosModules.throne = { ... }: {
    programs.throne = {
      enable = true;
      tunMode.enable = true;
    };
  };

  flake.nixosModules.vpn = { pkgs, ... }: {
    imports = [ self.nixosModules.throne ];

    environment.systemPackages = with pkgs; [
      sshuttle
      self.packages.${stdenv.hostPlatform.system}.outline-manager
    ];
  };
}
