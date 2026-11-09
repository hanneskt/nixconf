{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.hannes.services.trailbase;
in
{
  options.hannes.services.trailbase = {
    enable = mkEnableOption "TrailBase";

    domain = mkOption {
      type = types.str;
      default = "trail.klinckaert.be";
    };

    port = mkOption {
      type = types.port;
      default = 21073;
    };
  };

  config = mkIf cfg.enable {
    hannes.reverseProxy.services.trailbase = {
      domain = cfg.domain;
      port = cfg.port;
      blockedPaths = [
        "/_/admin*"
        "/api/_admin*"
      ];
    };

    systemd.services.trailbase = {
      description = "TrailBase";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        ExecStart = escapeShellArgs [
          (getExe pkgs.trailbase)
          "--depot"
          "/var/lib/trailbase"
          "--public-url"
          "https://${cfg.domain}"
          "run"
          "--address"
          "0.0.0.0:${toString cfg.port}"
        ];
        DynamicUser = true;
        StateDirectory = "trailbase";
        StateDirectoryMode = "0700";
        WorkingDirectory = "%S/trailbase";
        UMask = "0077";
        Restart = "on-failure";
        RestartSec = "10s";
      };
    };
  };
}
