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
              archive = "roc_nightly-linux_x86_64-2026-12-09-43f9ac8.tar.gz";
              hash = "sha256-xIZggkvTe3xUhqgCNiwHLiwhwtev0zsq44vTqdDXWM8=";
              directory = "roc_nightly-linux_x86_64-2026-12-09-43f9ac8";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-09-43f9ac8.tar.gz";
              hash = "sha256-gr0pLJMbY6CQ6JZ9TFTi9El3LS3txaF6cBtDKvbT3+o=";
              directory = "roc_nightly-linux_arm64-2026-12-09-43f9ac8";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-09-43f9ac8.tar.gz";
              hash = "sha256-9u2Il3dhOTbL/Lqu60hQs8Ib6yJFLnXvxzkjIM8PfaM=";
              directory = "roc_nightly-macos_x86_64-2026-12-09-43f9ac8";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-09-43f9ac8.tar.gz";
              hash = "sha256-jBroPm3l3VQJlGK6s1sHLQ1eU1aBeJV7I4zYkLR3Fds=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-09-43f9ac8";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-09-43f9ac8";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-09-43f9ac8/${nightly.archive}";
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
