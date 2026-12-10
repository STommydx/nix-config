{ pkgs, ... }:

{
  # vibe coding tools
  environment.systemPackages = with pkgs; [
    # claude-code-bin
    herdr-core # terminals for coding agents (hc)
    opencode
  ];
}
