{
  # Stop charging at 90% to slow battery wear; the laptop lives on the charger.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="power_supply", KERNEL=="macsmc-battery", ATTR{charge_control_end_threshold}="90"
  '';
}
