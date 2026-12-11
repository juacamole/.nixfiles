pkgs:
{
  name,
  stateFile,
  default,
  states,
  runtimeInputs ? [ ],
  preamble ? "",
  extraCommands ? { },
  writeFirst ? false,
  serviceDescription ? "Re-apply ${name} state on session start",
}:
let
  lib = pkgs.lib;

  byState = lib.listToAttrs (map (s: lib.nameValuePair s.state s) states);
  other = lib.findFirst (s: s.state != default) null states;
  applyOf = s: s.apply or s.set;

  switchTo = s:
    if writeFirst
    then "write_state ${s.state}; ${s.set}"
    else "${s.set}; write_state ${s.state}";

  commands =
    map (s: { name = s.command; body = switchTo s; }) states
    ++ [
      {
        name = "toggle";
        body = ''if [ "$(read_state)" = ${other.state} ]; then ${switchTo byState.${default}}; else ${switchTo other}; fi'';
      }
      {
        name = "status";
        body = "read_state";
      }
    ]
    ++ lib.mapAttrsToList (name: body: { inherit name body; }) extraCommands
    ++ [
      {
        name = "apply";
        body = ''if [ "$(read_state)" = ${other.state} ]; then ${applyOf other}; else ${applyOf byState.${default}}; fi'';
      }
    ];

  package = pkgs.writeShellApplication {
    inherit name;
    runtimeInputs = [ pkgs.coreutils ] ++ runtimeInputs;
    text = ''
      STATE_FILE=${stateFile}
      mkdir -p "$(dirname "$STATE_FILE")"

      read_state() { if [ -f "$STATE_FILE" ]; then cat "$STATE_FILE"; else echo ${default}; fi; }
      write_state() { printf '%s\n' "$1" > "$STATE_FILE"; }

      ${preamble}

      case "''${1:-}" in
      ${lib.concatMapStringsSep "\n" (c: "  ${c.name}) ${c.body} ;;") commands}
        *) echo "usage: ${name} {${lib.concatMapStringsSep "|" (c: c.name) commands}}" >&2; exit 2 ;;
      esac
    '';
  };
in {
  inherit package;

  service = {
    Unit = {
      Description = serviceDescription;
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${package}/bin/${name} apply";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
