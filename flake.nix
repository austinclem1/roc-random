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
              archive = "roc_nightly-linux_x86_64-2026-12-05-6dcdf8d.tar.gz";
              hash = "sha256-rh2btwgtuQISJ3wRpsR9KnclnuniyaAbhxC9GAfgJcI=";
              directory = "roc_nightly-linux_x86_64-2026-12-05-6dcdf8d";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-05-6dcdf8d.tar.gz";
              hash = "sha256-yvw3JrWLo0dORNMkAmG15nCp/gY/QYghE7mQq9j5gzA=";
              directory = "roc_nightly-linux_arm64-2026-12-05-6dcdf8d";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-05-6dcdf8d.tar.gz";
              hash = "sha256-LEMrDGXhw45qa1qVPVhCWs5dPZCFQhZdSC/dtkfwJ00=";
              directory = "roc_nightly-macos_x86_64-2026-12-05-6dcdf8d";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-05-6dcdf8d.tar.gz";
              hash = "sha256-hBDAAzGhyr8QG8TDB9h9cabsGtQHHm72l37KhUMIKOU=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-05-6dcdf8d";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-05-6dcdf8d";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-05-6dcdf8d/${nightly.archive}";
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
