{ config, lib, ... }:
{
  config = lib.mkIf (config.kuan.look == "calm") {
    # Uses the terminal's ANSI colours, so it follows `theme` through kitty.
    programs.starship = {
      enable = true;
      settings = {
        add_newline = true;
        format = "$directory$git_branch$git_status$line_break$character";
        right_format = "$cmd_duration$nix_shell";
        directory = {
          style = "bright-white";
          truncation_length = 3;
          truncation_symbol = "…/";
          truncate_to_repo = true;
        };
        git_branch = {
          format = "[$branch]($style) ";
          style = "bright-black";
        };
        git_status = {
          format = "([$all_status$ahead_behind]($style) )";
          style = "bright-black";
          modified = "*";
          staged = "+";
          untracked = "?";
          conflicted = "!";
          ahead = "↑$count";
          behind = "↓$count";
          stashed = "";
        };
        character = {
          success_symbol = "[›](white)";
          error_symbol = "[›](red)";
          vimcmd_symbol = "[‹](white)";
        };
        cmd_duration = {
          min_time = 5000;
          format = "[$duration]($style) ";
          style = "bright-black";
        };
        nix_shell = {
          format = "[nix]($style)";
          style = "bright-black";
        };
      };
    };
  };
}
