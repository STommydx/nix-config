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

  # Antigravity's Linux terminal sandbox only bind-mounts standard FHS paths plus
  # explicitly allowed read_file(...) entries, leaving /nix/store and Nix profile
  # symlinks unmounted (causing `exec /proc/self/exe: no such file or directory`
  # and missing PATH binaries). Keep both config files mutable and union-merge
  # only missing host-existing read-only paths; never expose /nix/var/nix/daemon-socket.
  antigravitySyncNixSandbox = pkgs.writeShellApplication {
    name = "antigravity-sync-nix-sandbox";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.jq
    ];
    text = ''
      dry_run=0
      case "''${1:-}" in
        "") ;;
        --dry-run) dry_run=1 ;;
        -h|--help)
          echo "Usage: antigravity-sync-nix-sandbox [--dry-run]"
          exit 0
          ;;
        *)
          echo "antigravity-sync-nix-sandbox: unknown argument: $1" >&2
          exit 2
          ;;
      esac

      home_dir="''${HOME:-${config.home.homeDirectory}}"
      xdg_config_home="''${XDG_CONFIG_HOME:-${config.xdg.configHome}}"
      xdg_data_home="''${XDG_DATA_HOME:-${config.xdg.dataHome}}"
      xdg_state_home="''${XDG_STATE_HOME:-${config.xdg.stateHome}}"
      user_name="''${USER:-$(id -un)}"

      has_cmd() {
        local bin="$1"
        command -v "$bin" >/dev/null 2>&1 \
          || [[ -x "/run/current-system/sw/bin/$bin" ]] \
          || [[ -x "/etc/profiles/per-user/$user_name/bin/$bin" ]] \
          || [[ -x "$home_dir/.nix-profile/bin/$bin" ]] \
          || [[ -x "$xdg_state_home/nix/profile/bin/$bin" ]]
      }

      candidates=(
        "/nix/store"
        "/nix/var/nix/profiles"
        "/run/current-system"
        "/etc/static"
        "/etc/profiles"
        "$home_dir/.nix-profile"
        "$xdg_state_home/nix/profile"
        "$xdg_state_home/nix/profiles"
        "$home_dir/.local/state/nix/profile"
        "$home_dir/.local/state/nix/profiles"
        "$xdg_config_home/direnv"
        "$xdg_data_home/direnv/allow"
      )

      rules=()
      declare -A seen=()
      for p in "''${candidates[@]}"; do
        if [[ -e "$p" && -z "''${seen[$p]:-}" ]]; then
          seen["$p"]=1
          rules+=("read_file($p)")
        fi
      done

      if [[ "''${#rules[@]}" -eq 0 ]]; then
        exit 0
      fi

      rules_json="$(printf '%s\n' "''${rules[@]}" | jq -R . | jq -s .)"

      merge_rules() {
        local target="$1"
        local path_json="$2"
        local create_if_missing="$3"
        local missing_hint="$4"

        if [[ ! -e "$target" && ! -L "$target" ]]; then
          if [[ "$create_if_missing" != "1" ]]; then
            if [[ -n "$missing_hint" ]]; then
              echo "antigravity-sync-nix-sandbox: $missing_hint"
            fi
            return 0
          fi

          if [[ "$dry_run" -eq 1 ]]; then
            echo "[dry-run] antigravity-sync-nix-sandbox: would create $target with ''${#rules[@]} Nix sandbox rules"
            return 0
          fi

          local target_dir tmp
          target_dir="$(dirname "$target")"
          mkdir -p "$target_dir"
          tmp="$(mktemp "$target_dir/.$(basename "$target").XXXXXX")"
          if jq -n --argjson path "$path_json" --argjson rules "$rules_json" \
            '{} | setpath($path; $rules)' >"$tmp"; then
            chmod 600 "$tmp"
            mv -f "$tmp" "$target"
            echo "antigravity-sync-nix-sandbox: seeded $target with ''${#rules[@]} Nix sandbox rules"
          else
            rm -f "$tmp"
            echo "antigravity-sync-nix-sandbox: warning: failed to generate $target" >&2
          fi
          return 0
        fi

        if [[ -L "$target" || ! -f "$target" || ! -w "$target" ]]; then
          echo "antigravity-sync-nix-sandbox: warning: skipping symlink or non-writable file $target" >&2
          return 0
        fi

        if ! jq -e --argjson path "$path_json" '
          def valid_path($p):
            if type != "object" then false
            else
              reduce $p[:-1][] as $k (
                { ok: true, cur: . };
                if .ok and (.cur == null or (.cur | type) == "object") then
                  { ok: true, cur: (if .cur == null then null else .cur[$k] end) }
                else
                  { ok: false, cur: null }
                end
              )
              | .ok
                and (.cur == null or (.cur | type) == "object")
                and ((if .cur == null then null else .cur[$p[-1]] end) | . == null or type == "array")
            end;
          valid_path($path)
        ' "$target" >/dev/null 2>&1; then
          echo "antigravity-sync-nix-sandbox: warning: skipping $target (invalid JSON or unexpected schema)" >&2
          return 0
        fi

        local missing_json missing_count
        missing_json="$(jq -c --argjson path "$path_json" --argjson rules "$rules_json" '
          $rules - (getpath($path) // [])
        ' "$target")"
        missing_count="$(jq 'length' <<<"$missing_json")"

        # Read-only no-op when all rules are already present (avoids clobbering concurrent writes).
        if [[ "$missing_count" -eq 0 ]]; then
          return 0
        fi

        if [[ "$dry_run" -eq 1 ]]; then
          echo "[dry-run] antigravity-sync-nix-sandbox: would add $missing_count rule(s) to $target: $missing_json"
          return 0
        fi

        local target_dir tmp
        target_dir="$(dirname "$target")"
        tmp="$(mktemp "$target_dir/.$(basename "$target").XXXXXX")"
        if jq --argjson path "$path_json" --argjson missing "$missing_json" '
          setpath($path; ((getpath($path) // []) + $missing))
        ' "$target" >"$tmp"; then
          chmod --reference="$target" "$tmp"
          mv -f "$tmp" "$target"
          echo "antigravity-sync-nix-sandbox: added $missing_count Nix sandbox rule(s) to $target"
        else
          rm -f "$tmp"
          echo "antigravity-sync-nix-sandbox: warning: failed to update $target" >&2
        fi
      }

      # Antigravity App (antigravity-hub): never pre-create config.json before first login/onboarding.
      app_hint=""
      if has_cmd antigravity; then
        app_hint="$home_dir/.gemini/config/config.json does not exist yet; run antigravity-sync-nix-sandbox after first Antigravity sign-in"
      fi
      merge_rules \
        "$home_dir/.gemini/config/config.json" \
        '["userSettings","globalPermissionGrants","allow"]' \
        0 \
        "$app_hint"

      # Antigravity CLI (antigravity-cli / agy): seed settings.json when agy is installed or initialized.
      seed_cli=0
      if has_cmd agy || [[ -d "$home_dir/.gemini/antigravity-cli" ]]; then
        seed_cli=1
      fi
      merge_rules \
        "$home_dir/.gemini/antigravity-cli/settings.json" \
        '["permissions","allow"]' \
        "$seed_cli" \
        ""
    '';
  };
in
{
  # settings for vibe coding tools
  home.packages = lib.mkIf pkgs.stdenv.hostPlatform.isLinux [
    antigravitySyncNixSandbox
  ];

  home.activation.antigravityNixSandbox = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
    lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [[ -v DRY_RUN ]]; then
        "${lib.getExe antigravitySyncNixSandbox}" --dry-run
      else
        "${lib.getExe antigravitySyncNixSandbox}"
      fi
    ''
  );

  home.sessionVariables = {
    CLAUDE_CONFIG_DIR = "${config.xdg.configHome}/claude"; # https://github.com/anthropics/claude-code/issues/1455
    HERMES_HOME = "${config.xdg.dataHome}/hermes";
  };

  # Scope PI_CODING_AGENT_DIR to omp only (not globally) so omp keeps all files
  # under XDG directories while deja indexes $XDG_DATA_HOME/omp/sessions once
  # under the omp harness instead of duplicating them under pi.
  home.file.".local/bin/omp" = {
    executable = true;
    text = ''
      #!/usr/bin/env sh
      set -eu

      data_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/omp"
      state_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/omp"
      cache_dir="''${XDG_CACHE_HOME:-$HOME/.cache}/omp"

      self=$(realpath "$0")
      old_ifs=$IFS
      IFS=:
      for dir in $PATH; do
        cand="$dir/omp"
        if [ -x "$cand" ] && [ "$(realpath "$cand")" != "$self" ]; then
          IFS=$old_ifs
          mkdir -p "$data_dir" "$state_dir" "$cache_dir"
          export PI_CODING_AGENT_DIR="''${PI_CODING_AGENT_DIR:-$data_dir}"
          exec "$cand" "$@"
        fi
      done
      IFS=$old_ifs

      echo "omp: command not found" >&2
      exit 127
    '';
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
