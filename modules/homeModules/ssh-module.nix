{ ... }:
{
  flake.homeModules.ssh =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) mkOption types;
      names =
        builtins.attrNames config.sshDevHosts
        ++ lib.mapAttrsToList (_: host: host.devAlias) config.sshDevHosts;
      aliases = lib.concatMap (name: [
        name
        "${name}-lan"
      ]) names;
      hostSettings =
        name: host:
        let
          dev = host.devAlias;
        in
        {
          "${dev} ${name}" = {
            HostName = host.cloudflareHost;
            ProxyCommand = "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";
          };
          "${dev}-lan ${name}-lan" = {
            HostName = host.lanHost;
            ProxyCommand = "none";
          };
          "${dev} ${name} ${dev}-lan ${name}-lan" = {
            HostKeyAlias = name;
            StrictHostKeyChecking = true;
            User = host.user;
            IdentityFile = host.identityFile;
            IdentitiesOnly = true;
            ServerAliveInterval = 15;
          };
          "${dev} ${dev}-lan" = {
            ExitOnForwardFailure = true;
            LocalForward = map (port: "localhost:${toString port} localhost:${toString port}") host.ports;
          };
        };
    in
    {
      options.sshDevHosts = mkOption {
        description = "SSH development hosts keyed by their plain SSH alias and pinned host-key name.";
        default = { };
        type = types.attrsOf (
          types.submodule {
            options = {
              devAlias = mkOption { type = types.str; };
              cloudflareHost = mkOption { type = types.str; };
              lanHost = mkOption { type = types.str; };
              user = mkOption { type = types.str; };
              identityFile = mkOption { type = types.str; };
              ports = mkOption { type = types.listOf (types.ints.between 1 65535); };
            };
          }
        );
      };

      config.programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        includes = [ "config.local" ];
        settings =
          assert lib.assertMsg
            (lib.all (name: builtins.match "[a-zA-Z0-9_][a-zA-Z0-9_.-]*" name != null) names)
            "sshDevHosts names and devAlias values must be single, literal SSH aliases (letters, digits, _, . or -).";
          assert lib.assertMsg (lib.allUnique (map lib.toLower aliases))
            "sshDevHosts aliases must be unique, including -lan variants (case-insensitive): ${lib.concatStringsSep ", " aliases}";
          lib.mkMerge (lib.mapAttrsToList hostSettings config.sshDevHosts);
      };
    };
}
