{
  description = "Tango development shell";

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
          name = "tango-dev";
          mariadb-data-dir = ".mariadb_data";
          venvDir = "./.venv";

          buildInputs = (with pkgs; [
            mariadb
            tango-database
            jive
            (pkgs.writeShellScriptBin "install-db" ''
              mariadb-install-db \
              --datadir=$PWD/${mariadb-data-dir} \
              --auth-root-authentication-method=normal \
              --character-set-server=latin1 \
              --collation_server=latin1_swedish_ci \
              "$@"
            '')
            (pkgs.writeShellScriptBin "run-db" ''
              mariadbd \
              --datadir=$PWD/${mariadb-data-dir} \
              --pid-file=$PWD/${mariadb-data-dir}/mysql.pid \
              --socket=$PWD/${mariadb-data-dir}/mysql.sock \
              "$@"
            '')
            (pkgs.writeShellScriptBin "connect-db" ''
              mariadb \
              --socket=$PWD/${mariadb-data-dir}/mysql.sock \
              "$@"
            '')
          ]) ++ (with pkgs.python314Packages; [
            python
            venvShellHook
            numpy
            ipython
          ]);

          postVenvCreation = ''
            unset SOURCE_DATE_EPOCH
            pip install --upgrade pip
            pip install pytango==10.3.2 sardana==3.8.0 itango==0.3.0
          '';
          postShellHook = ''
            # allow pip to install wheels
            unset SOURCE_DATE_EPOCH
          '';

          TANGO_ROOT = "${pkgs.tango-database}";
          TANGO_HOST = "127.0.0.1:10000";
        };
        devShell = self.devShells.${system}.default;
      }
    );
}
