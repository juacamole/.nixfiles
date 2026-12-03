{ config, lib, pkgs, ... }:
{
  config.programs.nixvim = lib.mkIf (config.kuan.look == "calm") {
    # Zenwritten for the UI, IntelliJ's editor colours for syntax (Dark on
    # ink, Light on white). Background is left to
    # kitty, so it follows `theme`.
    colorscheme = "zenwritten";
    globals = {
      zenbones_compat = 0;
      zenwritten_transparent_background = true;
      zenwritten_darken_comments = 30;
    };

    extraPlugins = [
      pkgs.vimPlugins.lush-nvim
      pkgs.vimPlugins.zenbones-nvim
    ];

    extraConfigLua = ''
      -- IntelliJ's default editor colours (New UI): Dark on ink, Light on
      -- white, laid over zenwritten. Plain code keeps the terminal's text
      -- colour, so bone on ink and ink on white.
      local intellij = {
        dark = {
          keyword = "#cf8e6d", string = "#6aab73", escape = "#cf8e6d",
          number = "#2aacb8", fn = "#56a8f5", field = "#c77dbb",
          comment = "#7a7e85", annotation = "#b3ae60", tag = "#d5b778",
          attr = "#bababa", cursorline = "#1c1f24", visual = "#214283",
          search = "#3a4a3f", match = "#43454a", linenr = "#4b5059",
          linenrCur = "#a1a3ab", split = "#2c3035", error = "#f75464",
          warn = "#e0bb65",
        },
        light = {
          keyword = "#0033b3", string = "#067d17", escape = "#0037a6",
          number = "#1750eb", fn = "#00627a", field = "#871094",
          comment = "#8c8c8c", annotation = "#9e880d", tag = "#0033b3",
          attr = "#174ad4", cursorline = "#fffae3", visual = "#a6d2ff",
          search = "#f2c55c", match = "#93d9d9", linenr = "#aeb3c2",
          linenrCur = "#767a8a", split = "#ebecf0", error = "#db3b4b",
          warn = "#c27d04",
        },
      }

      function IntelliJ(mode)
        local c = intellij[mode]
        local keyword = { fg = c.keyword }
        local fn = { fg = c.fn }
        local field = { fg = c.field }
        local str = { fg = c.string }
        local num = { fg = c.number }
        local const = { fg = c.field, italic = true }
        local plain = {}
        for g, v in pairs({
          Comment = { fg = c.comment, italic = true },
          ["@comment"] = { link = "Comment" },
          Keyword = keyword, Statement = keyword, Conditional = keyword,
          Repeat = keyword, Exception = keyword, StorageClass = keyword,
          Include = keyword, Boolean = keyword, Label = keyword,
          ["@keyword"] = keyword, ["@keyword.return"] = keyword,
          ["@keyword.function"] = keyword, ["@keyword.import"] = keyword,
          ["@keyword.conditional"] = keyword, ["@keyword.repeat"] = keyword,
          ["@keyword.exception"] = keyword, ["@keyword.modifier"] = keyword,
          ["@keyword.operator"] = keyword, ["@keyword.type"] = keyword,
          ["@boolean"] = keyword, ["@constant.builtin"] = keyword,
          ["@variable.builtin"] = keyword, ["@type.builtin"] = keyword,
          String = str, ["@string"] = str, Character = str,
          ["@string.escape"] = { fg = c.escape }, ["@string.special"] = { fg = c.escape },
          Number = num, Float = num, ["@number"] = num, ["@number.float"] = num,
          Function = fn, ["@function"] = fn, ["@function.method"] = fn,
          ["@function.builtin"] = fn, ["@constructor"] = plain,
          ["@function.call"] = plain, ["@function.method.call"] = plain,
          Type = plain, ["@type"] = plain, Identifier = plain, ["@variable"] = plain,
          ["@variable.parameter"] = plain, ["@module"] = plain,
          ["@property"] = field, ["@variable.member"] = field, ["@field"] = field,
          Constant = const, ["@constant"] = const,
          ["@attribute"] = { fg = c.annotation }, PreProc = { fg = c.annotation },
          ["@tag"] = { fg = c.tag }, ["@tag.attribute"] = { fg = c.attr },
          Operator = plain, Delimiter = plain, ["@punctuation"] = plain,
          ["@punctuation.bracket"] = plain, ["@punctuation.delimiter"] = plain,
          Special = { fg = c.escape },
          ["@markup.heading"] = { fg = c.keyword, bold = true },
          ["@markup.link"] = { fg = c.fn, underline = true },
          ["@markup.raw"] = str,
          CursorLine = { bg = c.cursorline }, CursorLineNr = { fg = c.linenrCur },
          LineNr = { fg = c.linenr }, Visual = { bg = c.visual },
          Search = { bg = c.search }, IncSearch = { bg = c.search },
          MatchParen = { bg = c.match }, WinSeparator = { fg = c.split },
          DiagnosticError = { fg = c.error }, DiagnosticWarn = { fg = c.warn },
          DiagnosticUnderlineError = { undercurl = true, sp = c.error },
          DiagnosticUnderlineWarn = { undercurl = true, sp = c.warn },
        }) do
          vim.api.nvim_set_hl(0, g, v)
        end
      end

      -- Reads the mode `theme` wrote; `theme` calls this again in every
      -- running nvim when the scheme flips.
      function KuanTheme()
        local f = io.open("${config.kuan.theme.stateDir}/mode")
        local mode = f and f:read("*l") or "dark"
        if f then f:close() end
        vim.o.background = mode == "light" and "light" or "dark"
        vim.cmd.colorscheme("zenwritten")
        for _, group in ipairs({
          "Normal", "NormalNC", "NormalFloat", "FloatBorder",
          "SignColumn", "StatusLine", "StatusLineNC",
          "EndOfBuffer", "MsgArea", "Pmenu", "TeleBorder"
        }) do
          vim.api.nvim_set_hl(0, group, { bg = "none", ctermbg = "none" })
        end
        -- Directories and file names use the terminal's own text colour (bone or
        -- ink): no blue folders, no per-filetype icon colours, git state only
        -- as a dimmer tone. The loop above already cleared Normal's fg.
        local dim = vim.api.nvim_get_hl(0, { name = "Comment" }).fg
        vim.api.nvim_set_hl(0, "Directory", { bold = true })
        for _, g in ipairs({
          "NeoTreeDirectoryName", "NeoTreeDirectoryIcon", "NeoTreeRootName",
          "NeoTreeFileName", "NeoTreeFileIcon", "NeoTreeFileNameOpened",
        }) do
          vim.api.nvim_set_hl(0, g, {})
        end
        for _, g in ipairs({
          "NeoTreeGitAdded", "NeoTreeGitModified", "NeoTreeGitUntracked",
          "NeoTreeGitDeleted", "NeoTreeGitRenamed", "NeoTreeGitStaged",
          "NeoTreeGitUnstaged", "NeoTreeGitConflict", "NeoTreeGitIgnored",
          "NeoTreeDotfile", "NeoTreeHiddenByName", "NeoTreeIndentMarker",
          "NeoTreeExpander",
        }) do
          vim.api.nvim_set_hl(0, g, { fg = dim })
        end
        IntelliJ(vim.o.background)
      end
      local ok, devicons = pcall(require, "nvim-web-devicons")
      if ok then devicons.setup({ color_icons = false }) end
      KuanTheme()

      local has_telescope, _ = pcall(require, "telescope")
      if has_telescope then
        require("actions-preview").setup {
          diff = {
            algorithm = "patience",
            ignore_whitespace = true,
          },
          telescope = require("telescope.themes").get_dropdown {
            winblend = 10,
            previewer = false,
          },
        }
      end
    '';

    plugins.lualine.settings.options = {
      theme = "auto";
      section_separators = "";
      component_separators = "";
    };
  };
}
