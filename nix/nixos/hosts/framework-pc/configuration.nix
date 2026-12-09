# framework-pc: Framework Desktop home server.
{ ... }:

{
  imports = [
    ./hardware-configuration.nix # generated on this machine; copy it in
    ./swap.nix
    ../../modules/base.nix
    ../../modules/users.nix
    ../../modules/ssh.nix
    ../../modules/tailscale.nix
    ../../modules/docker.nix
    ../../modules/desktop.nix
    ../../modules/neovim.nix
    ../../modules/shell.nix
    ../../modules/dotfiles.nix
    ../../modules/vault.nix
    ../../modules/packages.nix
    ../../modules/immich-nfs.nix
    ../../modules/variables.nix
    ../../modules/rex.nix
  ];

  networking.hostName = "framework-pc";
  homelab.truenas.address = "10.13.13.3";

  # Do NOT change after install. See `man configuration.nix`.
  system.stateVersion = "26.05";
}
