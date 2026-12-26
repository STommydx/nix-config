{ config, pkgs, ... }:

{

  boot.extraModulePackages = with config.boot.kernelPackages; [ v4l2loopback ];

  environment.systemPackages = with pkgs; [
    discord
    goverlay
    heroic
    lm_sensors
    mangohud
    obs-studio
    osu-lazer-bin
    # oversteer
    piper
    prismlauncher
    protonup-qt
    virt-manager
    # yuzu-mainline
  ];

  hardware.logitech.wireless = {
    enable = true;
  };

  # Driving wheels
  # hardware.new-lg4ff.enable = true;

  hardware.steam-hardware.enable = true;

  # For XBox controllers
  hardware.xpadneo.enable = true;

  # Linux gaming optimizations
  programs.gamemode.enable = true;

  # Temporary workaround for hid-parser failing to build with flit-core 4.2.0
  # (breaks solaar and logitech-udev-rules).
  # Remove once https://github.com/NixOS/nixpkgs/issues/607147 (PR #607160) reaches nixos-unstable.
  nixpkgs.overlays = [
    (_final: prev: {
      solaar = prev.solaar.override {
        python3Packages = prev.python3Packages // {
          hid-parser = prev.python3Packages.hid-parser.overridePythonAttrs (old: {
            postPatch = (old.postPatch or "") + ''
              substituteInPlace pyproject.toml \
                --replace-fail "'flit_core >=3.2,<4'" "'flit_core'"
            '';
          });
        };
      };
    })
  ];

  # Logitech device configuration
  programs.solaar.enable = true;

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
  };

  services.ratbagd.enable = true; # for configuring gaming devices, use with piper

}
