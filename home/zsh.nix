{ config, osConfig, ... }: {
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      nix-init = "printf 'use flake' > .envrc && direnv allow";
      e = "nvim";
      vim = "nvim";
      vi = "nvim";
      ff = "fastfetch";
      ll = "ls -la";
      lg = "lazygit";
      crun = "cargo run";
      impostor = "find . -maxdepth 3 -not -type l";
      logout = "hyprctl dispatch 'hl.dsp.exit()'";
      kys = "shutdown now";
      temp-claude = "CLAUDE_CODE_SKIP_PROMPT_HISTORY=1 claude";
    };

    initContent = ''
      nix-switch() {
        sudo -v || return
        ( while sleep 60; do sudo -n -v || exit; done ) &!
        local keep=$!
        {
          nh os switch ${config.home.homeDirectory}/.nixfiles --impure -H ${osConfig.networking.hostName} "$@"
        } always {
          kill $keep 2>/dev/null
        }
      }

      template() {
        if [ -z "$1" ]; then
          echo "usage: template <rust|c|cpp|java|python|generic> [dir]"; return 1
        fi
        local dir="''${2:-.}"
        mkdir -p "$dir" || return
        (cd "$dir" && nix flake init -t ~/.nixfiles#"$1") || return
        [ -f "$dir/.envrc" ] && direnv allow "$dir"
      }
    '';
  };

  programs.fzf = {
    enable = true;
    historyWidget.zsh.command = "";
  };
  programs.zoxide.enable = true;
  programs.nix-index.enable = true;

  programs.atuin = {
    enable = true;
    flags = [ "--disable-up-arrow" ];
  };

  programs.nh = {
    enable = true;
    flake = "${config.home.homeDirectory}/.nixfiles";
  };

  programs.git.enable = true;
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
}
