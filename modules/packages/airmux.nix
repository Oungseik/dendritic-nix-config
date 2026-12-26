{ ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      pname = "airmux";
      meta = {
        description = "Tmux session manager";
        homepage = "https://github.com/Oungseik/airmux";
        license = pkgs.lib.licenses.mit;
        mainProgram = pname;
      };
      linuxHashes = {
        x86_64 = "sha256-Ms0O8aB1j5MqYXGfMvy7wNMaZ8jXV/YMvaTlwvHVmjs=";
        aarch64 = "sha256-zW0cHgpzDU7mikeU4KJW/dVC5JemH9+krI57Vk4em1c=";
      };
    in
    {
      packages.airmux =
        if pkgs.stdenv.hostPlatform.isLinux then
          let
            version = "0.2.3";
            arch = pkgs.stdenv.hostPlatform.uname.processor;
          in
          pkgs.stdenvNoCC.mkDerivation {
            inherit pname version;

            src = pkgs.fetchurl {
              url = "${meta.homepage}/releases/download/linux-${version}/airmux-${arch}-unknown-linux-musl";
              hash = linuxHashes.${arch};
            };

            dontUnpack = true;
            dontBuild = true;
            dontStrip = true;

            installPhase = ''
              runHook preInstall
              install -Dm755 "$src" "$out/bin/airmux"
              runHook postInstall
            '';

            meta = meta // {
              platforms = [
                "x86_64-linux"
                "aarch64-linux"
              ];
              sourceProvenance = [ pkgs.lib.sourceTypes.binaryNativeCode ];
            };
          }
        else
          # The fork only publishes Linux binaries. Build the same commit on macOS.
          pkgs.rustPlatform.buildRustPackage {
            inherit pname meta;
            version = "0.2.3-unstable-2026-09-12";

            src = pkgs.fetchFromGitHub {
              owner = "Oungseik";
              repo = "airmux";
              rev = "77832c6ce353c41f8f0158e450b0ffe13725fca0";
              hash = "sha256-hbr1EyJB7NwBx9VAJG8ZPETJrZ7YQUFnzSW++gad3rQ=";
            };

            cargoHash = "sha256-ulD6LbGHnIJxCic/I+zo3INRwQ9oKTFfte26YqRvjdg=";

            # Several upstream tests mutate the process-wide working directory.
            RUST_TEST_THREADS = "1";
          };
    };
}
