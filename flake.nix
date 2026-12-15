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
              archive = "roc_nightly-linux_x86_64-2026-12-15-ab2d50c.tar.gz";
              hash = "sha256-E3Y1kfFeuN5gYM1ODLB925GsPOrQSlFCDz1CFrRrxsI=";
              directory = "roc_nightly-linux_x86_64-2026-12-15-ab2d50c";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-15-ab2d50c.tar.gz";
              hash = "sha256-qjDe0M0xNgWbc0AjcnXFZkXc3HZHDNn1jas+ZGnpQUs=";
              directory = "roc_nightly-linux_arm64-2026-12-15-ab2d50c";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-15-ab2d50c.tar.gz";
              hash = "sha256-nhL15DQTRUdyAedtHgCn+0PCxYijC6s6qTFMhy+VxB4=";
              directory = "roc_nightly-macos_x86_64-2026-12-15-ab2d50c";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-15-ab2d50c.tar.gz";
              hash = "sha256-yo0aHDVUwv3AnMYLGbtBVAqLNfZBzZoCJGMLtcQ3Gv0=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-15-ab2d50c";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-15-ab2d50c";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-15-ab2d50c/${nightly.archive}";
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
