{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-darwin"
        "x86_64-linux"
      ];
      perSystem =
        {
          pkgs,
          ...
        }:
        let
          nightly = {
            x86_64-linux = {
              archive = "roc_nightly-linux_x86_64-2026-12-28-23ebd0a.tar.gz";
              hash = "sha256-Z4xbTIf0UI123GvzjPkuPEKh6IxcYai6Ir/1u3WwMDA=";
              directory = "roc_nightly-linux_x86_64-2026-12-28-23ebd0a";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-28-23ebd0a.tar.gz";
              hash = "sha256-ZdD2MBs1u+qJ5Qu1kx/4rRiGSTrwxUAMYHfyu8JvjZ8=";
              directory = "roc_nightly-linux_arm64-2026-12-28-23ebd0a";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-28-23ebd0a.tar.gz";
              hash = "sha256-xfs/mGihFbQliMVShcJMG0C6r6rLr7YP6MY4CjRFXeg=";
              directory = "roc_nightly-macos_x86_64-2026-12-28-23ebd0a";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-28-23ebd0a.tar.gz";
              hash = "sha256-nmzQbEbSWgQ7G4ZiJG6LgBuUaawmSQ4FzSHaDyY7aug=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-28-23ebd0a";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-28-23ebd0a";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-28-23ebd0a/${nightly.archive}";
              inherit (nightly) hash;
            };
            dontBuild = true;
            unpackPhase = "tar -xzf $src";
            sourceRoot = ".";
            installPhase = ''
              mkdir -p $out/bin $out/lib
              install -m755 ${nightly.directory}/roc $out/bin/roc
              cp -R ${nightly.directory}/lib/. $out/lib/
            '';
          };
        in
        {
          devShells.default = pkgs.mkShell {
            name = "roc-random";
            packages = [
              roc-nightly
              pkgs.actionlint
              pkgs.nixfmt-rfc-style
              pkgs.nodePackages.prettier
            ];
          };
          formatter = pkgs.nixfmt-rfc-style;
        };
    };
}
