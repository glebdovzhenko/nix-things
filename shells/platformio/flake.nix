{
  description = "Platformio dev environment";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { self
    , nixpkgs
    , flake-utils
    , ...
    }:
    let
      overlays = [ ];
      systems = [ "x86_64-linux" ];
    in
    flake-utils.lib.eachSystem systems (
      system:
      let
        pkgs = import nixpkgs { inherit overlays system; };
      in
      {
        devShells.default = pkgs.mkShell rec {
          name = "platformio";

          buildInputs = [
            pkgs.platformio
            pkgs.avrdude
            pkgs.usbutils
          ];
          shellHook = ''
            export PLATFORMIO_CORE_DIR=$PWD/.platformio
          '';

        };
        devShell = self.devShells.${system}.default;
      }
    );
}
