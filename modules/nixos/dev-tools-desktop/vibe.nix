{ pkgs, ... }:

{
  # vibe coding tools with a GUI
  environment.systemPackages = with pkgs; [
    herdr-desktop # desktop app for herdr terminals and coding agents
  ];
}
