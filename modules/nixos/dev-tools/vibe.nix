{ inputs, pkgs, ... }:

let
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  # vibe coding tools
  environment.systemPackages = [
    # Keep coding agents on llm-agents.nix for faster model and feature updates.
    llmAgents.antigravity-cli
    # llmAgents.claude-code
    llmAgents.deja-vu # local search and recall over coding agent session history (deja)
    llmAgents.omp

    # Keep herdr on nixpkgs for NixOS-specific fixes (remote machine static
    # binaries, Zig unwind fix, reproducible build ID) and version alignment
    # with pkgs.herdr-desktop.
    pkgs.herdr-core # terminals for coding agents (hc)
  ];
}
