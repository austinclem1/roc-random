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
              archive = "roc_nightly-linux_x86_64-2026-12-16-0107675.tar.gz";
              hash = "sha256-2dMpUR4GoNPO75LLNQ9R0zyIvRpszZzqiAe1V0OHRyQ=";
              directory = "roc_nightly-linux_x86_64-2026-12-16-0107675";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-16-0107675.tar.gz";
              hash = "sha256-gAIFw0ghuygFnlt00qBeA61X+FGvIEtHtHaDHDRHhnQ=";
              directory = "roc_nightly-linux_arm64-2026-12-16-0107675";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-16-0107675.tar.gz";
              hash = "sha256-LIox3KFB7PlRNo8QdxivEgVnxaVuK6dibi8MP2Xo2r0=";
              directory = "roc_nightly-macos_x86_64-2026-12-16-0107675";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-16-0107675.tar.gz";
              hash = "sha256-ydN5UVakN6g0o3xjKpCLeA8k8/Fxf7BAxSD/eD+zrMQ=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-16-0107675";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-16-0107675";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-16-0107675/${nightly.archive}";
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
