{
  programs.nixvim.plugins.which-key = {
    enable = true;
    settings.delay = 0;
    settings.win.border = "single";
    settings.spec = [
      { __unkeyed-1 = "<leader>c"; group = "Code"; }
      { __unkeyed-1 = "<leader>u"; group = "UI/Utils"; }
      { __unkeyed-1 = "<leader>b"; group = "Buffer"; }
      { __unkeyed-1 = "g"; desc = "Goto"; }
    ];
  };
}
