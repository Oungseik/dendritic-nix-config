{ ... }:
{
  flake.nixosModules.kernelModuleCertificates =
    {
      config,
      lib,
      options,
      pkgs,
      ...
    }:
    let
      inherit (config.boot) extraModuleCertificates kernelPackages;
      moduleDir = "lib/modules/${kernelPackages.kernel.modDirVersion}";
      image = kernelPackages.rebuildImage {
        modulesTree =
          if extraModuleCertificates == [ ] then
            config.system.modulesTree
          else
            pkgs.concatTextFile {
              name = "kernel-module-certificates";
              destination = "/${moduleDir}/modules.cer";
              files = map (file: "${config.system.modulesTree}/${moduleDir}/${file}") (
                [ "modules.cer" ] ++ extraModuleCertificates
              );
            };
      };
      kernel = "${image}/${config.system.boot.loader.kernelFile}";
    in
    {
      options.boot.extraModuleCertificates = lib.mkOption {
        type = lib.types.listOf (lib.types.pathWith { absolute = false; });
        default = [ ];
        description = "Additional DER certificates relative to the kernel's versioned module directory.";
      };

      config.system.systemBuilderCommands = lib.mkAfter ''
        test -s ${kernel}
        ln -sfn ${kernel} "$out/kernel"
      '';

      # The stock bootspec writer names the original image, not $out/kernel.
      config.boot.bootspec.writer = ''
        ${options.boot.bootspec.writer.default}
        spec="$out/${config.boot.bootspec.filename}"
        ${pkgs.buildPackages.jq}/bin/jq -e --arg kernel ${kernel} '
          select(."org.nixos.bootspec.v1".kernel) | ."org.nixos.bootspec.v1".kernel = $kernel
        ' "$spec" > "$spec.tmp"
        mv "$spec.tmp" "$spec"
      '';
    };
}
