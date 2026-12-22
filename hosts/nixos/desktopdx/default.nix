{
  inputs,
  outputs,
  pkgs,
  ...
}:

{

  imports = [
    ../../../profiles/nixos/alltheway-desktop
    ../../../systems/baremetal-amd
    ../../../users/stommydx
    inputs.home-manager.nixosModules.home-manager
    ./hardware-configuration.nix
    ./disk-config.nix
    ./backup.nix
    ./tailscale-work-proxy.nix
  ];

  # Home Manager setting for host
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.users.stommydx = {
    imports = [
      ../../../profiles/homeManager/alltheway-desktop
    ];
  };
  # Special thanks to random guy on reddit!
  # https://www.reddit.com/r/NixOS/comments/1bqzg78/pass_specialargs_into_extraspecialargs_when_using/
  home-manager.extraSpecialArgs = { inherit inputs outputs; };

  boot.plymouth.enable = true;
  # Linux 6.18.42 resulted in a kernel panic; the NTFS driver requires Linux 7.1+.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # Disable kernel memory allocation profiling (CONFIG_MEM_ALLOC_PROFILING) to
  # avoid __pgalloc_tag_sub page-fault oopses and RCU stalls during heavy reclaim.
  boot.kernelParams = [ "sysctl.vm.mem_profiling=never" ];
  boot.supportedFilesystems = [ "ntfs" ]; # enable ntfs support for windows partition mounting

  # Some random tools/programs, not sure which module they belong to...
  environment.systemPackages = with pkgs; [
    remmina
    transmission_4-gtk
    usbutils
    # ventoy # https://github.com/NixOS/nixpkgs/issues/404663
  ];

  networking.hostName = "desktopdx";

  users.users.stommydx.extraGroups = [
    "adbusers"
    "docker"
    "kvm"
    "libvirtd"
  ];

}
