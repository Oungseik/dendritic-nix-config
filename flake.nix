{
  description = "My personal NixOS and Home Manager configurations";

  outputs =
    { self }:
    let
      pins = import ./.tack;
      # flake-parts reads self.inputs to provide pkgs to perSystem modules.
      inputs = pins // {
        self = self // {
          inputs = pins;
        };
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
