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
      image = config.boot.kernelPackages.rebuildImage {
        inherit (config.system) modulesTree;
      };
      kernel = "${image}/${config.system.boot.loader.kernelFile}";
    in
    {
      # Use the selected kernel's modules.cer without forcing signature enforcement.
      system.systemBuilderCommands = lib.mkAfter ''
        test -s ${kernel}
        ln -sfn ${kernel} "$out/kernel"
      '';

      # The stock bootspec writer names the original image, not $out/kernel.
      boot.bootspec.writer = ''
        ${options.boot.bootspec.writer.default}
        spec="$out/${config.boot.bootspec.filename}"
        ${pkgs.buildPackages.jq}/bin/jq -e --arg kernel ${kernel} '
          select(."org.nixos.bootspec.v1".kernel) | ."org.nixos.bootspec.v1".kernel = $kernel
        ' "$spec" > "$spec.tmp"
        mv "$spec.tmp" "$spec"
      '';
    };
}
