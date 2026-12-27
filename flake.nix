{
  description = "Kestrel Cloud Agent & Linux dev VM Home Manager environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }:
    let
      mkKestrelHome =
        {
          system,
          username ? "ubuntu",
          homeDirectory ? "/home/${username}",
        }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
          };
          modules = [
            ./home
            {
              home.username = username;
              home.homeDirectory = homeDirectory;
            }
          ];
        };
    in
    {
      homeManagerModules.default = ./home;

      homeConfigurations = {
        kestrel = mkKestrelHome { system = "x86_64-linux"; };
        kestrel-arm64 = mkKestrelHome { system = "aarch64-linux"; };
      };

      packages = {
        x86_64-linux.default = self.homeConfigurations.kestrel.activationPackage;
        aarch64-linux.default = self.homeConfigurations.kestrel-arm64.activationPackage;
      };
    };
}
