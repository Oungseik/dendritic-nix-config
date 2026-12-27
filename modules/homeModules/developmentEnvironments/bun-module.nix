{ ... }:
{
  flake.homeModules.bun =
    { config, pkgs, ... }:
    let
      version = "1.5.0";
      release =
        name: hash:
        pkgs.fetchurl {
          url = "https://github.com/oven-sh/bun/releases/download/bun-v${version}/${name}.zip";
          inherit hash;
        };
      src =
        {
          x86_64-linux = release "bun-linux-x64-baseline" "sha256-leV+7L4V1FcLA1O60Onu4zZWyKTlM67oZ3ga2+LacB0=";
          aarch64-darwin = release "bun-darwin-aarch64" "sha256-8ZTCyXwYzzseVbW+hrzG8x2PthThltomaYbfRAJ+bmc=";
        }
        .${pkgs.stdenv.hostPlatform.system} or null;
      bun =
        if src != null && pkgs.lib.versionOlder pkgs.bun.version version then
          pkgs.bun.overrideAttrs { inherit version src; }
        else
          pkgs.bun;
      bunHome = "${config.home.homeDirectory}/.bun";
    in
    {
      home.packages = [ bun ];
      home.sessionVariables.BUN_INSTALL = bunHome;
      home.sessionPath = [ "${bunHome}/bin" ];
    };
}
