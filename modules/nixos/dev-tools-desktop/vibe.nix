{ inputs, pkgs, ... }:

let
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  # vibe coding tools with a GUI
  environment.systemPackages = [
    # Keep coding agents on llm-agents.nix for faster model and feature updates.
    llmAgents.antigravity-hub # Antigravity desktop app
    llmAgents.hermes-desktop # Hermes Agent desktop app

    # Keep on nixpkgs (alongside pkgs.herdr-core) for NixOS-specific fixes
    # (unwrapped binary so terminal PATH stays clean, Zig unwind fix, libGL/xdg-open).
    pkgs.herdr-desktop # desktop app for herdr terminals and coding agents
  ];
}
