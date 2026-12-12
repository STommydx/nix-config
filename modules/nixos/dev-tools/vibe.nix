{ inputs, pkgs, ... }:

let
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  # vibe coding tools
  environment.systemPackages = [
    llmAgents.antigravity-cli
    # llmAgents.claude-code
    llmAgents.herdr-core # terminals for coding agents (hc)
    llmAgents.omp
  ];
}
