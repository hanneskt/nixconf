{
  config,
  lib,
  ...
}:

with lib;
let
  cfg = config.hannes.autoUpgrade;
in
{
  options.hannes.autoUpgrade = {
    enable = mkEnableOption "daily upgrades from the flake on GitHub";

    flake = mkOption {
      type = types.str;
      default = "github:hanneskt/nixconf";
    };
  };

  config = mkIf cfg.enable {
    system.autoUpgrade = {
      enable = true;
      flake = "${cfg.flake}#${config.networking.hostName}";
      dates = "04:00";
      randomizedDelaySec = "45min";
      persistent = true;
      allowReboot = false;
      flags = [ "-L" ];
      runGarbageCollection = true;
    };

    nix.gc.options = "--delete-older-than 7d";

    nix.settings.auto-optimise-store = true;
  };
}
