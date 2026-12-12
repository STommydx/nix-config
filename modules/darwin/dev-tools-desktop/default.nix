{ pkgs, ... }:

{

  # use homebrew for GUI tools
  environment.systemPackages = with pkgs; [
    nixd # make nixd available in zed editor
  ];

  fonts.packages = with pkgs; [
    # Extra monospace fonts
    fira
    meslo-lg
    open-sans
    source-sans
    source-serif
    roboto
    ubuntu-classic
    # Nerd Fonts for icons
    nerd-fonts._0xproto
    nerd-fonts.droid-sans-mono
    nerd-fonts.jetbrains-mono
    nerd-fonts.meslo-lg
    nerd-fonts.ubuntu-sans
  ];

  homebrew = {
    casks = [
      "atomicjar/tap/testcontainers-desktop"
      "google-chrome" # extra chrome based browser for web development
      "jetbrains-toolbox"
      "orbstack"
      "zed"
    ];
    taps = [
      "atomicjar/tap"
    ];
  };

}
