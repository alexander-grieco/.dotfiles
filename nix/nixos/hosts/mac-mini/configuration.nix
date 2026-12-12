# framework-pc: Framework Desktop home server.
{ ... }:

{
  imports = [
    ./hardware-configuration.nix # generated on this machine; copy it in
    ../../modules/backup.nix
    ../../modules/base.nix
    ../../modules/desktop.nix
    ../../modules/docker.nix
    ../../modules/dotfiles.nix
    ../../modules/immich-nfs.nix
    ../../modules/neovim.nix
    ../../modules/packages.nix
    ../../modules/rex.nix
    ../../modules/shell.nix
    ../../modules/ssh.nix
    ../../modules/tailscale.nix
    ../../modules/users.nix
    ../../modules/variables.nix
    ../../modules/vault.nix
  ];

  networking.hostName = "mac-mini";
  homelab.truenas.address = "10.13.13.3";

  # Do NOT change after install. See `man configuration.nix`.
  system.stateVersion = "26.05";
}
