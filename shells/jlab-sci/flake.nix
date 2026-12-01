{
  description = "Jupyterlab & plots";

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
        devShells.default = pkgs.mkShell
          rec {
            name = "jlab-sci";

            buildInputs = with pkgs; [
              python3Packages.python
              python3Packages.numpy
              python3Packages.scipy
              python3Packages.pandas
              python3Packages.matplotlib
              python3Packages.plotly
              python3Packages.dash
              python3Packages.jupyterlab
            ];

          };
        devShell = self.devShells.${system}.default;
      }
    );
}
