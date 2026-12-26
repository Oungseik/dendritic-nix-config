{ lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      version = "0.15.9";
      # The release archive omits the channel definitions and shell templates.
      assets = pkgs.fetchFromGitHub {
        owner = "alexpasmantier";
        repo = "television";
        tag = version;
        hash = "sha256-JrQUFlhAAaB+VGP184I44hSsIyfCaTMNXxyPp0E5GM0=";
      };
    in
    {
      packages = lib.optionalAttrs (system == "x86_64-linux") {
        television = pkgs.stdenvNoCC.mkDerivation {
          pname = "television";
          inherit version;

          src = pkgs.fetchurl {
            url = "https://github.com/alexpasmantier/television/releases/download/${version}/tv-${version}-x86_64-unknown-linux-musl.tar.gz";
            hash = "sha256-NBDjQTL05E/UOccR8IwVs6IfUWMGV8sD8kiyx67z4po=";
          };

          nativeBuildInputs = [
            pkgs.installShellFiles
            pkgs.writableTmpDirAsHomeHook
          ];
          dontBuild = true;
          dontStrip = true;

          installPhase = ''
            runHook preInstall
            install -Dm755 tv "$out/bin/tv"
            installManPage doc/tv.1
            cp -r ${assets}/cable "$out/share/cable"

            # Keep key bindings separate from ordinary completions, as in nixpkgs.
            mkdir -p "$out/share/television"
            for shell in bash zsh fish; do
              ./tv init "$shell" > "init.$shell"
              awk -v dest="$out/share/television/completion.$shell" '
                NR == FNR { marker = $0; nextfile }
                !found && index($0, marker) == 1 { found = 1 }
                found { print > dest; next }
                { print }
              ' ${assets}/television/utils/shell/completion.$shell "init.$shell" > "completion.$shell"
              installShellCompletion --cmd tv "completion.$shell"
            done
            ./tv init nu > "$out/share/television/completion.nu"
            runHook postInstall
          '';

          meta = {
            description = "Terminal fuzzy finder";
            homepage = "https://github.com/alexpasmantier/television";
            license = lib.licenses.mit;
            mainProgram = "tv";
            platforms = [ "x86_64-linux" ];
            sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
          };
        };
      };
    };
}
