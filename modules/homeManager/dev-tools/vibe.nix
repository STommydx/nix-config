{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  dejaExe = lib.getExe llmAgents.deja-vu;
  dejaSyncPath = lib.makeBinPath [
    llmAgents.deja-vu
    pkgs.git
    pkgs.openssh
  ];
  dejaSyncEnv = {
    CLAUDE_CONFIG_DIR = "${config.xdg.configHome}/claude";
    HERMES_HOME = "${config.xdg.dataHome}/hermes";
    XDG_CACHE_HOME = config.xdg.cacheHome;
    XDG_CONFIG_HOME = config.xdg.configHome;
    XDG_DATA_HOME = config.xdg.dataHome;
    XDG_STATE_HOME = config.xdg.stateHome;
  };
in
{
  # settings for vibe coding tools
  home.sessionVariables = {
    CLAUDE_CONFIG_DIR = "${config.xdg.configHome}/claude"; # https://github.com/anthropics/claude-code/issues/1455
    HERMES_HOME = "${config.xdg.dataHome}/hermes";
  };

  programs.git.ignores = [
    # LLM context files and memory, should be explicitly committed
    "CLAUDE.md"
    "CRUSH.md"
    "GEMINI.md"
    "QWEN.md"
  ];

  # Declarative equivalent of `deja install sync-timer` (runs `deja sync` every
  # 30 minutes; no-op on hosts with no registered peers).
  systemd.user = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    services.deja-sync = {
      Unit = {
        Description = "deja: exchange memory with the machines this one syncs with";
      };
      Service = {
        Type = "oneshot";
        Environment = lib.mapAttrsToList (k: v: "${k}=${v}") (
          dejaSyncEnv
          // {
            PATH = "${dejaSyncPath}:/run/current-system/sw/bin:/usr/bin:/bin";
          }
        );
        ExecStart = "\"${dejaExe}\" sync";
      };
    };

    timers.deja-sync = {
      Unit = {
        Description = "deja sync every 30 minutes";
      };
      Timer = {
        OnBootSec = "5min";
        OnUnitActiveSec = "30min";
        Persistent = true;
      };
      Install = {
        WantedBy = [ "timers.target" ];
      };
    };
  };

  launchd.agents.deja-sync = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = true;
    config = {
      Label = "com.deja-vu.sync";
      ProgramArguments = [
        dejaExe
        "sync"
      ];
      EnvironmentVariables = dejaSyncEnv // {
        PATH = "${dejaSyncPath}:/usr/bin:/bin";
      };
      StartInterval = 1800;
      RunAtLoad = false;
      ProcessType = "Background";
    };
  };
}
