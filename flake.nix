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
              archive = "roc_nightly-linux_x86_64-2026-12-21-7b8f42a.tar.gz";
              hash = "sha256-2QzIia3ROEjrq5P1JT/I0BxL3CaK0hYGRoTewITLu/A=";
              directory = "roc_nightly-linux_x86_64-2026-12-21-7b8f42a";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-21-7b8f42a.tar.gz";
              hash = "sha256-Juv5Z2gwosJfxZUzdFxM9P7LdtNBBXBFHvu6v7eqd9A=";
              directory = "roc_nightly-linux_arm64-2026-12-21-7b8f42a";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-21-7b8f42a.tar.gz";
              hash = "sha256-GmwyGxy1cpNfAWh1kH/prpFY7tETRvHH25VXWfsIGvc=";
              directory = "roc_nightly-macos_x86_64-2026-12-21-7b8f42a";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-21-7b8f42a.tar.gz";
              hash = "sha256-VbkqamdOfWV1Sk1+W5Pxz4RZRq7rCb7Uv2TIgciuiBc=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-21-7b8f42a";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-21-7b8f42a";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-21-7b8f42a/${nightly.archive}";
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
