# General packages that need no configuration beyond being installed.
# Anything needing real setup (services, options) gets its own module.
{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    go
    cargo
    rustc
    terraform

    # Inspecting data and APIs
    jq
    yq-go # YAML

    # Networking
    dnsutils # dig, nslookup
    wget
    lsof # what's listening / holding a port: lsof -i :8443
    tcpdump # packet capture, for when a connection silently fails

    # System
    btop # process / CPU / memory / disk overview
    ncdu # find what's using disk space (Docker images, volumes)
    tree # directory listings

    # Docker
    lazydocker # terminal UI for containers, logs and stats

    # Claude
    claude-code

    # Nix tooling (used by nvim: nil_ls LSP, nixfmt format-on-save, statix lint)
    nil
    nixfmt-rfc-style
    statix
    deadnix
  ];
}
