# XDG Base Directory Hall of Shame

Hardcoded and partially hardcoded offenders that ignore the [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/) and have no clean, complete environment variable or config override.

See [xdg.nix](./xdg.nix) for the tools that *can* be relocated via environment variables or native Home Manager options.

## 1. Hardcoded Offenders (Stuck in `~`)

| Path in `~` | Application / Component | Upstream Issue | Status & Notes |
| --- | --- | --- | --- |
| `.ssh` | OpenSSH | [OpenSSH Bugzilla #2050](https://bugzilla.mindrot.org/show_bug.cgi?id=2050) | **RESOLVED WONTFIX.** Maintainers cite legacy compatibility, security boundary simplicity, and OpenSSH not being desktop software. |
| `.pki` | Mozilla NSS / Chromium / Electron | [Mozilla Bugzilla #818686](https://bugzilla.mozilla.org/show_bug.cgi?id=818686) | Hardcodes `~/.pki/nssdb` across Chromium/Electron apps despite newer NSS XDG paths. |
| `.steam`, `.steampath`, `.steampid` | Valve Steam | [ValveSoftware/steam-for-linux#1890](https://github.com/ValveSoftware/steam-for-linux/issues/1890) | Open since 2013. Moving without faking `$HOME` breaks Steam/Proton games. |
| `.var` | Flatpak | [flatpak/flatpak#191](https://github.com/flatpak/flatpak/issues/191) ([also #1651](https://github.com/flatpak/flatpak/issues/1651), [#3997](https://github.com/flatpak/flatpak/issues/3997)) | Hardcodes `~/.var/app/<app-id>` for sandboxed app state; backward-compatibility blocks migration. |
| `.thunderbird` | Mozilla Thunderbird | [Mozilla Bugzilla #259356](https://bugzilla.mozilla.org/show_bug.cgi?id=259356) | Legendary 20+ year Mozilla XDG bug. Only cache uses `~/.cache/thunderbird`; profiles remain in `~/.thunderbird`. |
| `.cloudflared` | Cloudflare Tunnel CLI | [cloudflare/cloudflared#119](https://github.com/cloudflare/cloudflared/issues/119) | Hardcodes `~/.cloudflared` for auth tokens (`cert.pem` / SSH tokens) with no config-dir env override. |
| `.dart-tool`, `.flutter` | Dart SDK & Flutter | [dart-lang/sdk#41560](https://github.com/dart-lang/sdk/issues/41560) ([also #60922](https://github.com/dart-lang/sdk/issues/60922)) | `PUB_CACHE` and `ANALYZER_STATE_LOCATION_OVERRIDE` move caches, but `.dart-tool` (telemetry) and `.flutter` still land in `~`. |
| `.emulator_console_auth_token` | Android Emulator | [Google Issue Tracker #160478861](https://issuetracker.google.com/issues/160478861) | `ANDROID_USER_HOME` moves `.android/`, but the emulator still drops `.emulator_console_auth_token` directly into `~`. |
| `.skiko` | JetBrains Skiko (Skia JVM bindings) | [JetBrains/skiko#707](https://github.com/JetBrains/skiko/issues/707) | Extracts native `.so` binaries to `~/.skiko` via `user.home`; no env var (only JVM `-Dskiko.library.path`). |
| `.gemini` | Google Antigravity / Gemini CLI | [google-gemini/gemini-cli#7280](https://github.com/google-gemini/gemini-cli/issues/7280) ([also #23796](https://github.com/google-gemini/gemini-cli/issues/23796)) | Gemini CLI gained `GEMINI_CLI_HOME`, but Antigravity actively hardcodes `~/.gemini/antigravity` (`ANTIGRAVITY_APP_DATA_DIR`). |
| `.qwen` | Qwen Code CLI | [QwenLM/qwen-code#1210](https://github.com/QwenLM/qwen-code/issues/1210) | Hardcodes `~/.qwen` for OAuth credentials, settings, and state. |
| `.agents` | Cross-Agent Skills Convention | *(No single upstream issue — ecosystem convention)* | Shared skills directory (`~/.agents/skills`) read by multiple coding agents and tools. |

## 2. Partial Offenders (Main Data Moved, Stub Still Stuck in `~`)

| Path in `~` | Application | What Moved | What Still Leaks into `~` | Upstream Issue |
| --- | --- | --- | --- | --- |
| `.mozilla` | Mozilla Firefox | Profile moved to `$XDG_CONFIG_HOME/mozilla/firefox` via `programs.firefox.configPath` | Compatibility symlink + `native-messaging-hosts` | [Mozilla Bugzilla #259356](https://bugzilla.mozilla.org/show_bug.cgi?id=259356) |
| `.java/fonts` | OpenJDK | `.userPrefs` moved via `_JAVA_OPTIONS=-Djava.util.prefs.userRoot=...` | OpenJDK font manager still hardcodes `~/.java/fonts` | [OpenJDK JDK-8290140](https://bugs.openjdk.org/browse/JDK-8290140) |
| `.vscode` | Visual Studio Code | `extensions/` moved via `VSCODE_EXTENSIONS` | `argv.json` and `cli/` remain hardcoded in `~/.vscode` | [microsoft/vscode#3884](https://github.com/microsoft/vscode/issues/3884) |
| `.claude/ide` | Claude Code (IDE ext.) | CLI config/state moved via `CLAUDE_CONFIG_DIR` | IDE extensions still write lockfiles to `~/.claude/ide/*.lock` | [anthropics/claude-code#1455](https://github.com/anthropics/claude-code/issues/1455) |
| `.lmstudio-home-pointer` | LM Studio | `.lmstudio` moved to `$XDG_DATA_HOME/lmstudio` | 24-byte pointer file `~/.lmstudio-home-pointer` must stay in `~` (no env var) | [lmstudio-ai/lmstudio-bug-tracker#2015](https://github.com/lmstudio-ai/lmstudio-bug-tracker/issues/2015) |

## 3. Intentionally Kept or Deferred (Not True Offenders)

- **`.zshenv`** — Home Manager bootstrap shim sourcing `$XDG_CONFIG_HOME/zsh/.zshenv` (only avoidable via system-level `/etc/zshenv`).
- **`.face`** — Explicitly placed in [../base-desktop/default.nix](../base-desktop/default.nix) for GNOME avatar support.
- **`.icons`, `.themes`, `.Xresources`** — Managed Home Manager / Stylix symlinks for X11/GTK compatibility.
- **`.omp`** — Supports `PI_CODING_AGENT_DIR` / `omp config init-xdg`, intentionally deferred while `deja` indexes `~/.omp/agent/sessions`.
