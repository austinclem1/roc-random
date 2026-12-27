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
              archive = "roc_nightly-linux_x86_64-2026-12-27-0d0b2b8.tar.gz";
              hash = "sha256-mCJF/ocBbH35QAkEcUHB/gJ1KkrHdSMcW+cUVVU6pEA=";
              directory = "roc_nightly-linux_x86_64-2026-12-27-0d0b2b8";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-27-0d0b2b8.tar.gz";
              hash = "sha256-eZMTKl3y3wtDO/Gws/w8tOyIHgZddDSQ/G8GRw+xu9E=";
              directory = "roc_nightly-linux_arm64-2026-12-27-0d0b2b8";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-27-0d0b2b8.tar.gz";
              hash = "sha256-Bh9Kg09o2sjBAN3kjOk9GAqsxs/IvYIZO5PiFg028so=";
              directory = "roc_nightly-macos_x86_64-2026-12-27-0d0b2b8";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-27-0d0b2b8.tar.gz";
              hash = "sha256-MLYSO1Ap3DrjTrVj8VKDZXIAuCDigW5dleb58VdCcVw=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-27-0d0b2b8";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-27-0d0b2b8";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-27-0d0b2b8/${nightly.archive}";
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
