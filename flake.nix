{
  description = "Snyk Studio flake for NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        packages.default = pkgs.stdenv.mkDerivation rec {
          pname = "snyk";
          version = "1.1302.1";

          src = pkgs.fetchurl {
            url = "https://github.com/snyk/cli/releases/download/v${version}/snyk-linux";
            sha256 = "07s0rz79jymq2hzifik1dpd8z9racgdcj2nvp4348wp5pc12p893";
          };

          dontUnpack = true;

          nativeBuildInputs = [ pkgs.autoPatchelfHook ];
          buildInputs = [ pkgs.glibc ];

          installPhase = ''
            mkdir -p $out/bin
            cp $src $out/bin/snyk
            chmod +x $out/bin/snyk
          '';
        };

        apps.default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/snyk";
        };
      }
    );
}

