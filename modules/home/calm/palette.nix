# Two schemes: ink (blue-black, bone text) and a light one modelled on
# IntelliJ's default Light theme (New UI): white editor, #f7f8fa header,
# its blue accent and its syntax colours. Every program
# themes from these; theme.nix renders one file set per scheme and the
# `theme` command flips between them at runtime. The bar mirrors these
# values in quickshell/Theme.qml, which cannot import Nix.
#
#   base surface raised line   desktop, bars and panels, chips, 1px rules
#   text bright muted          labels, primary text, disabled
#   accent                     focus and "on"; the only colour on screen
#   selection cursor           terminal selection and caret
#   red green yellow blue magenta cyan   status and terminal ANSI, desaturated
#   ansiBlack ansiWhite ...    the terminal's black and white slots
{
  dark = {
    base = "#131518";
    surface = "#17191d";
    raised = "#222529";
    line = "#2c3035";

    text = "#9c988f";
    bright = "#ddd6c6";
    muted = "#5c5f65";

    accent = "#8ea5a6";
    # libadwaita's nearest named accent.
    gtkAccent = "slate";
    selection = "#222529";
    cursor = "#9c988f";

    red = "#c48b82";
    green = "#95a88c";
    yellow = "#c4ab7c";
    blue = "#8a9fb6";
    magenta = "#a895ae";
    cyan = "#88a8a8";

    ansiBlack = "#222529";
    ansiBrightBlack = "#4e5258";
    ansiWhite = "#9c988f";
    ansiBrightWhite = "#ddd6c6";
  };

  light = {
    base = "#ffffff";
    surface = "#f7f8fa";
    raised = "#dfe1e5";
    line = "#ebecf0";

    text = "#6c707e";
    bright = "#080808";
    muted = "#a8adbd";

    accent = "#3574f0";
    gtkAccent = "blue";
    selection = "#a6d2ff";
    cursor = "#000000";

    red = "#c7222d";
    green = "#067d17";
    yellow = "#9e880d";
    blue = "#0033b3";
    magenta = "#871094";
    cyan = "#00627a";

    # Light terminals swap black and white so "white on black" stays legible.
    ansiBlack = "#dfe1e5";
    ansiBrightBlack = "#8c8c8c";
    ansiWhite = "#6c707e";
    ansiBrightWhite = "#080808";
  };
}
