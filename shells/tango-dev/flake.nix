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

          buildInputs = with pkgs; [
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
          ];
          TANGO_ROOT = "${pkgs.tango-database}";
          TANGO_HOST = "127.0.0.1:10000";
        };
        devShell = self.devShells.${system}.default;
      }
    );
}
