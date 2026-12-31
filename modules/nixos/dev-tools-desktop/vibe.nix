{ inputs, pkgs, ... }:

let
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

  # Workaround for numtide/llm-agents.nix commit 297731d renaming the wrapped
  # binary to `antigravity-app` without updating desktopItems (`antigravity-hub.desktop`
  # and `StartupWMClass=Antigravity`), breaking runtime dock icon matching.
  # Remove once fixed upstream in numtide/llm-agents.nix.
  antigravity-hub =
    pkgs.runCommand "antigravity-hub-${llmAgents.antigravity-hub.version}"
      {
        inherit (llmAgents.antigravity-hub) meta;
      }
      ''
        mkdir -p "$out/share/applications"
        for entry in "${llmAgents.antigravity-hub}"/*; do
          name="$(basename "$entry")"
          [ "$name" = "share" ] || ln -s "$entry" "$out/$name"
        done
        for entry in "${llmAgents.antigravity-hub}"/share/*; do
          name="$(basename "$entry")"
          [ "$name" = "applications" ] || ln -s "$entry" "$out/share/$name"
        done
        substitute \
          "${llmAgents.antigravity-hub}/share/applications/antigravity-hub.desktop" \
          "$out/share/applications/antigravity-app.desktop" \
          --replace-fail "StartupWMClass=Antigravity" "StartupWMClass=antigravity-app"
      '';
in
{
  # vibe coding tools with a GUI
  environment.systemPackages = [
    # Keep coding agents on llm-agents.nix for faster model and feature updates.
    antigravity-hub # Antigravity desktop app
    llmAgents.hermes-desktop # Hermes Agent desktop app

    # Keep on nixpkgs (alongside pkgs.herdr-core) for NixOS-specific fixes
    # (unwrapped binary so terminal PATH stays clean, Zig unwind fix, libGL/xdg-open).
    pkgs.herdr-desktop # desktop app for herdr terminals and coding agents
  ];
}
