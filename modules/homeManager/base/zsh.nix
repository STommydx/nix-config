{
  config,
  lib,
  ...
}:

{
  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    history.path = "${config.xdg.stateHome}/zsh/history";

    # Native vi-mode keymap (emits `bindkey -v` at mkOrder 530, before fzf/starship/plugins)
    defaultKeymap = "viins";
    localVariables = {
      # Reduce <Esc> key-sequence timeout from 400ms (40) to 10ms (1)
      KEYTIMEOUT = 1;
    };
    setOptions = [
      # Allow `#` in Normal mode to comment out and stash a command to history
      "INTERACTIVE_COMMENTS"
    ];

    autosuggestion.enable = true;
    historySubstringSearch.enable = true;
    syntaxHighlighting.enable = true;

    initContent = lib.mkMerge [
      # Ergonomic vi-mode bindings & cursor indicator (default order 1000):
      # Runs before zsh-syntax-highlighting; add-zle-hook-widget composes with
      # Starship's zle-keymap-select regardless of relative order.
      ''
        # Allow Backspace / Ctrl-W / Ctrl-U past insert start
        bindkey -M viins '^?' backward-delete-char
        bindkey -M viins '^H' backward-delete-char
        bindkey -M viins '^W' backward-kill-word
        bindkey -M viins '^U' backward-kill-line

        # Open current command in $EDITOR via Ctrl-X Ctrl-E (keeps `v` for Visual mode)
        autoload -Uz edit-command-line
        zle -N edit-command-line
        bindkey -M vicmd '^X^E' edit-command-line
        bindkey -M viins '^X^E' edit-command-line

        # Cursor shape indicator (block in Normal, underline in Replace, beam in Insert)
        if [[ "$TERM" != "dumb" && "$TERM" != "linux" ]]; then
          _vi_cursor_shape() {
            case $KEYMAP in
              vicmd) print -n '\e[2 q' ;;
              *)
                if [[ $ZLE_STATE == *overwrite* ]]; then
                  print -n '\e[4 q'
                else
                  print -n '\e[6 q'
                fi
                ;;
            esac
          }
          autoload -Uz add-zle-hook-widget
          add-zle-hook-widget zle-keymap-select _vi_cursor_shape
          add-zle-hook-widget zle-line-init _vi_cursor_shape
        fi
      ''

      # Runs last (mkAfter / 1500), after zsh-history-substring-search
      (lib.mkAfter ''
        bindkey -M vicmd 'k' history-substring-search-up
        bindkey -M vicmd 'j' history-substring-search-down
      '')
    ];
  };
}
