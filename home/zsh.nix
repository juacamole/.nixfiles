{ config, osConfig, ... }: {
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      nix-switch = "nh os switch ${config.home.homeDirectory}/.nixfiles --impure -H ${osConfig.networking.hostName}";
      nix-init = "printf 'use flake' > .envrc && direnv allow";
      e = "nvim";
      vim = "nvim";
      vi = "nvim";
      ff = "fastfetch";
      ll = "ls -la";
      crun = "cargo run";
      impostor = "find . -maxdepth 3 -not -type l";
      logout = "hyprctl dispatch 'hl.dsp.exit()'";
      kys = "shutdown now";
    };

    initContent = ''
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
