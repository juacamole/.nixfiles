{ config, lib, ... }:
{
  config = lib.mkIf (config.kuan.look == "calm") {
    kuan.theme.files."gazelle.toml" = p: ''
      [colors.primary]
      foreground = "${p.bright}"
      background = "${p.base}"
      [colors.normal]
      red = "${p.accent}"
      yellow = "${p.accent}"
    '';

    xdg.configFile."gazelle/theme.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.kuan.theme.stateDir}/current/gazelle.toml";
  };
}
