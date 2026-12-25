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
    # flake.lock is bumped daily by .github/workflows/update-flake-lock.yml
    system.autoUpgrade = {
      enable = true;
      flake = "${cfg.flake}#${config.networking.hostName}";
      dates = "04:00";
      randomizedDelaySec = "45min";
      persistent = true;
      allowReboot = false;
      flags = [ "-L" ];
    };

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    nix.optimise.automatic = true;
  };
}
