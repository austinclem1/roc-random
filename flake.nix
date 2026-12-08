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
              archive = "roc_nightly-linux_x86_64-2026-12-08-e7b92d0.tar.gz";
              hash = "sha256-EkOwJjuemwEj3YwhfzWmCYyRf+YK8Y+qVbeLeonreNs=";
              directory = "roc_nightly-linux_x86_64-2026-12-08-e7b92d0";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-08-e7b92d0.tar.gz";
              hash = "sha256-6MvF2oVgMGQlwddD81i5Fq5WemBTA1lhzu6ykG4imlc=";
              directory = "roc_nightly-linux_arm64-2026-12-08-e7b92d0";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-08-e7b92d0.tar.gz";
              hash = "sha256-JwmaTQ435ByyWysBItGbkBaKJV0eDBhtPofgP+Ge5RY=";
              directory = "roc_nightly-macos_x86_64-2026-12-08-e7b92d0";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-08-e7b92d0.tar.gz";
              hash = "sha256-vxxQHYCyl36wthrLr5hYBcKUmEq7TFE4k2sPGoKwwI8=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-08-e7b92d0";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-08-e7b92d0";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-08-e7b92d0/${nightly.archive}";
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
