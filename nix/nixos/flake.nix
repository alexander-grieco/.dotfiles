{
  description = "Alex's NixOS machines";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    # Reuse our nixpkgs instead of downloading nixos-hardware's own copy.
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";
    # rex
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
  };

  outputs =
    { nixpkgs, nixos-hardware, rex, ... }:
    {
      # Name must match networking.hostName: a plain `sudo nixos-rebuild switch`
      # picks the configuration named after the machine's hostname.
      nixosConfigurations.framework-pc = nixpkgs.lib.nixosSystem {
        modules = [
          ./hosts/framework-pc/configuration.nix
          nixos-hardware.nixosModules.framework-desktop-amd-ai-max-300-series
          rex.nixosModules.default
        ];
      };
      nixosConfigurations.mac-mini = nixpkgs.lib.nixosSystem {
        modules = [
          ./hosts/mac-mini/configuration.nix
          nixos-hardware.nixosModules.common-pc-ssd
          rex.nixosModules.default
        ];
      };
    };
}
