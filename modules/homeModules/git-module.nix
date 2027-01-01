{ self, ... }: {
  flake.homeModules.git = { lib, pkgs, ... }: {
    home.packages =
      let
        packages = self.packages.${pkgs.stdenv.hostPlatform.system};
      in
      lib.optional (packages ? diffbandit) packages.diffbandit;

    programs = {
      gh.enable = true;
      git = {
        enable = true;
        settings = {
          init.defaultBranch = "main";
          format.pretty = "[%C(yellow)%h%C(reset)] %C(blue)%ad%C(reset) | %s%d [%an]";
          log.date = "short";
          user.name = "Min Aung Thu Win";
          user.email = "mhemaungthuwin@gmail.com";
        };
      };
    };
  };
}
