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
        version = "0.6.1";
        src = fetchGit {
          url = "https://github.com/chattocorp/chatto.git";
          ref = "refs/tags/v${version}";
          rev = "61cae0f1b7851792f975dc27b652c35e9bc7285f";
        };
      };

      # Generation tools; bring your own Elixir, since only the protox version matters.
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            buf
            protobuf
          ];
        };
      });
    };
}
