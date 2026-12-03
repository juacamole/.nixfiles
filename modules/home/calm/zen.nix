{ config, lib, ... }:
let
  profile = config.kuan.zenProfile;
  dir = ".config/zen/${profile}";
in {
  options.kuan.zenProfile = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "abcd1234.Default Profile";
    description = ''
      Zen's profile directory under ~/.config/zen (`Path=` in profiles.ini).
      The calm look puts its userChrome.css, userContent.css and user.js there.
    '';
  };

  config = lib.mkIf (config.kuan.look == "calm" && profile != null) {
    home.file."${dir}/chrome/userChrome.css".source = ./zen/userChrome.css;
    home.file."${dir}/chrome/userContent.css".source = ./zen/userContent.css;

    # Zen applies these at every start. They stay in prefs.js after a swap
    # back to classic, which is harmless there: classic is always dark.
    home.file."${dir}/user.js".text = ''
      // The calm look (modules/home/calm/zen.nix).
      user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
      // Follow the system light/dark that `theme` sets, for the UI and pages.
      user_pref("zen.view.window.scheme", 2);
      user_pref("browser.theme.toolbar-theme", 2);
      user_pref("browser.theme.content-theme", 2);
      // Fewer animations, in the browser and on sites that honour it.
      user_pref("ui.prefersReducedMotion", 1);
      user_pref("zen.watermark.enabled", false);
    '';
  };
}
