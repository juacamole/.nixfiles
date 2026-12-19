{ config, lib, pkgs, ... }:
{
  config.programs.nixvim = {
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
          keyword = "#0036ff", string = "#00a01e", escape = "#ff0080",
          number = "#ff5000", fn = "#009ad6", field = "#d600d6",
          type = "#8a00ff", call = "#0080b0", const = "#f08c00",
          comment = "#8c8c8c", annotation = "#c8a800", tag = "#0036ff",
          attr = "#009ad6", cursorline = "#fffae3", visual = "#a6d2ff",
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
        local const = { fg = c.const or c.field, italic = true }
        local typ = { fg = c.type }
        local call = { fg = c.call }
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
          ["@variable.builtin"] = keyword, ["@type.builtin"] = c.type and typ or keyword,
          String = str, ["@string"] = str, Character = str,
          ["@string.escape"] = { fg = c.escape }, ["@string.special"] = { fg = c.escape },
          Number = num, Float = num, ["@number"] = num, ["@number.float"] = num,
          Function = fn, ["@function"] = fn, ["@function.method"] = fn,
          ["@function.builtin"] = fn, ["@constructor"] = typ,
          ["@function.call"] = call, ["@function.method.call"] = call,
          Type = typ, ["@type"] = typ, Identifier = plain, ["@variable"] = plain,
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
        local dim = vim.api.nvim_get_hl(0, { name = "Comment" }).fg
        vim.api.nvim_set_hl(0, "Directory", { bold = true })
        for _, g in ipairs({
          "NeoTreeDirectoryName", "NeoTreeRootName",
          "NeoTreeFileName", "NeoTreeFileNameOpened",
        }) do
          vim.api.nvim_set_hl(0, g, {})
        end
        for _, g in ipairs({ "NeoTreeDirectoryIcon", "NeoTreeFileIcon", "DevIconDefault" }) do
          vim.api.nvim_set_hl(0, g, { link = "Normal" })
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
        local has_lualine, lualine = pcall(require, "lualine")
        if has_lualine then lualine.setup() end
      end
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
            borderchars = {
              prompt = { "─", "│", " ", "│", "┌", "┐", "│", "│" },
              results = { "─", "│", "─", "│", "├", "┤", "┘", "└" },
              preview = { "─", "│", "─", "│", "┌", "┐", "┘", "└" },
            },
          },
        }
      end
    '';

    plugins.web-devicons.settings.color_icons = false;

    plugins.lualine.settings.options = {
      globalstatus = true;
      section_separators = "";
      component_separators = "";
      theme.__raw = ''
        function()
          local function fg(group)
            local c = vim.api.nvim_get_hl(0, { name = group, link = false }).fg
            return c and string.format("#%06x", c) or "NONE"
          end
          local quiet = { fg = fg("Comment"), bg = "NONE" }
          local text = { fg = fg("Normal"), bg = "NONE" }
          local function mode(group)
            return { a = { fg = fg(group), bg = "NONE", gui = "bold" }, b = quiet, c = text, z = quiet }
          end
          return {
            normal = mode("Normal"),
            insert = mode("Function"),
            visual = mode("Keyword"),
            replace = mode("DiagnosticError"),
            command = mode("Normal"),
            inactive = mode("Comment"),
          }
        end
      '';
    };
  };
}
