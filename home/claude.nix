{ lib, pkgs, ... }: {
  home.packages = with pkgs; [
    claude-code
    claude-monitor
  ];

  programs.zsh.sessionVariables = {
    CLAUDE_CODE_MAX_OUTPUT_TOKENS = "1048576";
    API_TIMEOUT_MS = "1800000";
    BUN_CONFIG_HTTP_IDLE_TIMEOUT = "3600";
  };

  programs.zsh.shellAliases.claude-local = lib.concatStringsSep " " [
    "CLAUDE_CODE_MAX_OUTPUT_TOKENS=16384"
    "ANTHROPIC_BASE_URL=http://localhost:11434"
    "ANTHROPIC_AUTH_TOKEN=ollama"
    "ANTHROPIC_MODEL=qwen3-coder-next"
    "ANTHROPIC_SMALL_FAST_MODEL=qwen3-coder-next"
    "claude"
  ];
}
