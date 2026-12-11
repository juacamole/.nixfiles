{ config, lib, osConfig, ... }:
let
  claudeLocal = lib.concatStringsSep " " [
    "BUN_CONFIG_HTTP_IDLE_TIMEOUT=3600"
    "CLAUDE_CODE_MAX_OUTPUT_TOKENS=16384"
    "ANTHROPIC_BASE_URL=http://localhost:11434"
    "ANTHROPIC_AUTH_TOKEN=ollama"
    "ANTHROPIC_MODEL=qwen3-coder-next"
    "ANTHROPIC_SMALL_FAST_MODEL=qwen3-coder-next"
    "claude"
  ];
in {
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      nix-switch = "nh os switch ${config.home.homeDirectory}/.nixfiles --impure -H ${osConfig.networking.hostName}";
      nix-init = "printf 'use flake' > .envrc && direnv allow";
      claude-local = claudeLocal;
      gemini = "npx https://github.com/google-gemini/gemini-cli";
      e = "nvim";
      vim = "nvim";
      vi = "nvim";
      ff = "fastfetch";
      ll = "ls -la";
      crun = "cargo run";
      impostor = "find . -maxdepth 3 -not -type l";
      logout = "hyprctl dispatch exit";
      kys = "shutdown now";
      retard = "reboot";
      ":3" = "echo 'kys'";
    };

    sessionVariables = {
      ANDROID_HOME = "/opt/android/sdk";
      ANDROID_SDK_ROOT = "/opt/android/sdk";
      CAPACITOR_ANDROID_STUDIO_PATH = "/opt/android-studio/bin/studio.sh";
    };

    initContent = ''
      export PATH=$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/platform-tools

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
