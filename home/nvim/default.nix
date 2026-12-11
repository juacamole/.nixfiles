{ pkgs, inputs, ... }: {
  imports = [
    ./options.nix
    ./keymaps.nix
    ./lsp.nix
    ./plugins/ui.nix
    ./plugins/explorer.nix
    ./plugins/which-key.nix
    ./plugins/completion.nix
    ./plugins/format.nix
    ./plugins/dap.nix
    ./plugins/terminal.nix
    ./plugins/telescope.nix
    ./plugins/session.nix
    ./theme.nix
  ];

  programs.nixvim = {
    enable = true;
    nixpkgs.source = inputs.nixpkgs;
    defaultEditor = true;
    withNodeJs = true;

    extraConfigLuaPre = ''
      vim.g.mapleader = " "
      vim.g.maplocalleader = " "
    '';

    extraPlugins = [
      (pkgs.vimUtils.buildVimPlugin {
        name = "actions-preview";
        src = inputs.actions-preview;
      })
    ];
  };
}
