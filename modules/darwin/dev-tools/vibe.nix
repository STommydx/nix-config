{ inputs, pkgs, ... }:

let
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  # vibe coding tools
  environment.systemPackages = [
    llmAgents.antigravity-cli
    # llmAgents.claude-code
    llmAgents.deja-vu # local search and recall over coding agent session history (deja)
    llmAgents.omp
  ];
}
