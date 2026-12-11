{
  description = "Tango development shell";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/77099ba97546c23edd1d647f3bb62aaf425b9355";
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
            (pkgs.writeShellScriptBin "run-dbds" ''
              Databaseds 2 -ORBendPoint giop:tcp:$TANGO_HOST "$@"
            '')
          ]) ++ (with pkgs.python314Packages; [
              python
              ipython
              matplotlib
              pyqt5
              numpy_1
              #scipy
              #pandas
            ]) ++ (with pkgs;[
            python314Packages.venvShellHook
            qt5.qttools.dev
            zlib
          ]);

          postVenvCreation = ''
            unset SOURCE_DATE_EPOCH
            pip install --upgrade pip
            #pip install pytango sardana taurus itango pyqtgraph
          '';
          postShellHook = ''
            # allow pip to install wheels
            unset SOURCE_DATE_EPOCH
          '';

          TANGO_ROOT = "${pkgs.tango-database}";
          TANGO_HOST = "127.0.0.1:10000";
          QT_QPA_PLATFORM_PLUGIN_PATH = "${pkgs.qt5.qtbase.bin}/lib/qt-${pkgs.qt5.qtbase.version}/plugins";
          LD_LIBRARY_PATH = "${pkgs.stdenv.cc.cc.lib}/lib:${pkgs.zlib}/lib";
        };
        devShell = self.devShells.${system}.default;
      }
    );
}
