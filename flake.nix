{
  description = "Generated Elixir client for Chatto's Connect API";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # The Chatto release mix chatto.generate generates from; bump with the servers.
      lib.chatto = rec {
        version = "0.6.2";
        src = fetchGit {
          url = "https://github.com/chattocorp/chatto.git";
          ref = "refs/tags/v${version}";
          rev = "3ca1ded86a4116e61e3964745fad0c9918bf0afa";
        };
      };

      devShells = forAllSystems (
        pkgs:
        let
          beamPackages = pkgs.beam29Packages;
        in
        {
          # Generation tools; bring your own Elixir, since only the protox version matters.
          default = pkgs.mkShell {
            packages = with pkgs; [
              buf
              protobuf
            ];
          };

          ci = pkgs.mkShell {
            env = {
              ERL_CRASH_DUMP_SECONDS = 30;
              MIX_PATH = "${beamPackages.hex}/lib/erlang/lib/hex/ebin";
              MIX_REBAR3 = pkgs.lib.getExe beamPackages.rebar3;
            };

            packages = [
              beamPackages.elixir_1_20
              beamPackages.erlang
            ];
          };
        }
      );
    };
}
