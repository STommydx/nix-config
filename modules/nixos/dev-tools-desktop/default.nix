{ pkgs, ... }:

{
  imports = [
    ./vibe.nix
  ];

  environment.systemPackages = with pkgs; [
    google-chrome # extra chrome based browser for web development
    jetbrains-toolbox
    zed-editor # text editor and IDE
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

}
