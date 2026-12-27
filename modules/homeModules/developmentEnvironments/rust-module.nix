{ ... }: {
  flake.homeModules.rustDevelopmentEnvironment =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cargoHome = "${config.home.homeDirectory}/.cargo";
      rustupHome = "${config.home.homeDirectory}/.rustup";
      target = pkgs.stdenv.hostPlatform.rust.rustcTarget;
    in
    {
      home.packages = [ pkgs.gdb ];

      home.sessionVariables = {
        CARGO_HOME = cargoHome;
        RUSTUP_HOME = rustupHome;
      };
      home.sessionPath = [ "${cargoHome}/bin" ];

      home.activation.installRustToolchain = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        export CARGO_HOME=${lib.escapeShellArg cargoHome}
        export RUSTUP_HOME=${lib.escapeShellArg rustupHome}
        rustup="$CARGO_HOME/bin/rustup"

        if [[ ! -x "$rustup" ]]; then
          installRustup() (
            tmpDir=$(mktemp -d)
            trap 'rm -rf "$tmpDir"' EXIT
            cd "$tmpDir"
            url=https://static.rust-lang.org/rustup/dist/${target}/rustup-init
            ${pkgs.curl}/bin/curl -q --proto '=https' --tlsv1.2 -fsSL --fail-early \
              -O "$url" -O "$url.sha256"
            sha256sum --check rustup-init.sha256
            chmod +x rustup-init
            # Home Manager's activation PATH omits the linker that rustup-init probes.
            CC=${pkgs.stdenv.cc}/bin/cc ./rustup-init -y --no-modify-path --default-toolchain none
          )
          run --quiet installRustup
        else
          run "$rustup" self update
        fi

        run "$rustup" toolchain install stable --profile default --default --no-self-update \
          --component rust-analyzer,rust-src,rustfmt,clippy
      '';
    };
}
