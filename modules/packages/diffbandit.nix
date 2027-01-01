{ lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      version = "0.3.0";
      binary = pkgs.stdenvNoCC.mkDerivation {
        pname = "diffbandit";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://github.com/CoreyKaylor/diffbandit/releases/download/v${version}/diffbandit-v${version}-x86_64-unknown-linux-gnu.tar.gz";
          hash = "sha256-RV79XeeSurBOiI3KdovlmULmNeQY1TrfA8YsNV11tzg=";
        };

        nativeBuildInputs = [ pkgs.autoPatchelfHook ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib ];
        dontBuild = true;
        dontStrip = true;

        installPhase = ''
          runHook preInstall
          install -Dm755 diffbandit "$out/bin/diffbandit"
          ln -s diffbandit "$out/bin/git-diffbandit"
          runHook postInstall
        '';

        meta = {
          description = "Terminal diff viewer, three-way merge tool and Git workbench";
          homepage = "https://github.com/CoreyKaylor/diffbandit";
          license = lib.licenses.asl20;
          mainProgram = "diffbandit";
          platforms = [ "x86_64-linux" ];
          sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
        };
      };
    in
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") {
        diffbandit =
          if lib.versionAtLeast (pkgs.diffbandit.version or "0") version then pkgs.diffbandit else binary;
      };
    };
}
