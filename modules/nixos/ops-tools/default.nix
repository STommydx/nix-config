{ inputs, pkgs, ... }:

{

  imports = [
    inputs.nix-index-database.nixosModules.nix-index
  ];

  environment.systemPackages = with pkgs; [
    age
    ansible
    ansible-lint
    cloudflared
    ctop
    deploy-rs # for deploying nixos configurations
    duf
    iperf # network speed testing
    fastfetch # :D
    fluxcd # Flux CD CLI
    kubectl # Kubernetes CLI
    kubernetes-helm # Helm CLI for Kubernetes
    kustomize # Kubernetes YAML customization tool
    opentofu # Terraform witho shxt license
    rclone
    restic
    sops # managing secrets
    talosctl # Talos Linux CLI
    valkey # for valkey-cli to manage Redis and Valkey instances
    yq # YAML query and manipulation
  ];

  programs.iotop.enable = true;

  # Nix index for searching packages
  programs.command-not-found.enable = false; # use nix-index instead
  programs.nix-index.enable = true;
  programs.nix-index-database.comma.enable = true;

  virtualisation.docker.enable = true;

}
