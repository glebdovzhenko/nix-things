{
  description = "Tango, Sardana & Spock";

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
          name = "tango-spock";
          venvDir = "./.venv";

          buildInputs =
            with pkgs.python312Packages;
            [
              python
              venvShellHook
            ];

          postVenvCreation = ''
            unset SOURCE_DATE_EPOCH
            pip install --upgrade pip
          '';
          postShellHook = ''
            # allow pip to install wheels
            unset SOURCE_DATE_EPOCH
          '';
        };
        devShell = self.devShells.${system}.default;
      }
    );
}
