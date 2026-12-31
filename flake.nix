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
              archive = "roc_nightly-linux_x86_64-2026-12-31-c54e76d.tar.gz";
              hash = "sha256-Oj2FwNXnlHjkMr+mh7oIYow18/QoMsGZlvQU5hNm9bc=";
              directory = "roc_nightly-linux_x86_64-2026-12-31-c54e76d";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-31-c54e76d.tar.gz";
              hash = "sha256-6uLvsTArFFZFmlru/kd/GLvtZBUd78FhpqNhdjSyhws=";
              directory = "roc_nightly-linux_arm64-2026-12-31-c54e76d";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-31-c54e76d.tar.gz";
              hash = "sha256-XGE98X6zRCWq6ivBmMSLprAOghasuWucMODT3mjoHVg=";
              directory = "roc_nightly-macos_x86_64-2026-12-31-c54e76d";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-31-c54e76d.tar.gz";
              hash = "sha256-j259ydpWv29yFZG/h/Tgid7i/QYaIAR6Ig/Lq4dYdjA=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-31-c54e76d";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-31-c54e76d";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-31-c54e76d/${nightly.archive}";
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
