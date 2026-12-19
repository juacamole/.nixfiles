{ config, lib, pkgs, ... }:
{
  programs.nixvim = {
    extraPackages = [
      pkgs.imagemagick
    ];

    plugins = {
      treesitter = {
        enable = true;
        highlight.enable = true;
        indent.enable = true;
      };

      render-markdown = {
        enable = true;
        settings.debounce = 0;
      };

      snacks.settings = {
        indent.enabled = true;
        words.enabled = true;
        image.enabled = true;
      };

      web-devicons.enable = true;

      bufferline = {
        enable = true;
        settings.options = {
          separator_style = "thin";
          always_show_bufferline = false;
          show_buffer_close_icons = false;
          show_close_icon = false;
          indicator.style = "none";
          close_command.__raw = "function(n) Snacks.bufdelete(n) end";
          right_mouse_command.__raw = "function(n) Snacks.bufdelete(n) end";
          offsets = [
            {
              filetype = "neo-tree";
              text = "";
              separator = true;
            }
          ];
        };
      };

      lualine = {
        enable = true;
        settings = {
          sections = {
            lualine_a = [ "mode" ];
            lualine_b = [ "branch" ];
            lualine_c = [ "filename" ];
            lualine_x = [ "diagnostics" ];
            lualine_y.__empty = null;
            lualine_z = [ "location" ];
          };
          extensions = [
            "neo-tree"
          ];
        };
      };

      noice = {
        enable = true;
        settings = {
          cmdline.view = "cmdline";
          views = {
            hover.border.style = "single";
            popup.border.style = "single";
            cmdline_input.border.style = "single";
            confirm.border.style = "single";
          };
        };
      };
    };
  };
}
