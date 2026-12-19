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

      bufferline = {
        enable = true;
        settings.options = {
          separator_style = "thin";
          always_show_bufferline = true;
          close_command.__raw = "function(n) Snacks.bufdelete(n) end";
          right_mouse_command.__raw = "function(n) Snacks.bufdelete(n) end";
          offsets = [
            {
              filetype = "neo-tree";
              text = "File Explorer";
              text_align = "left";
              separator = true;
            }
          ];
        };
      };

      lualine = {
        enable = true;
        settings = {
          sections = {
            lualine_a = [ { __unkeyed-1 = "mode"; icon = ""; } ];
            lualine_y = [ "progress" ];
            lualine_z = [ "location" ];
          };
        };
      };

      noice = {
        enable = true;
        settings.cmdline.view = "cmdline";
      };
    };
  };
}
