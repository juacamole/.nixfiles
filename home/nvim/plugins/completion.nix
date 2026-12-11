{
  programs.nixvim.plugins.friendly-snippets.enable = true;

  programs.nixvim.plugins.blink-cmp = {
    enable = true;
    settings = {
      keymap.preset = "default";
      completion = {
        documentation.auto_show = true;
        accept.auto_brackets.enabled = true;
      };
      signature.enabled = true;
      sources.default = [ "lsp" "path" "snippets" "buffer" ];
    };
  };
}
