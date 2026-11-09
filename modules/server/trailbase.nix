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

    adminPort = mkOption {
      type = types.port;
      default = 21074;
      description = "admin UI and admin APIs";
    };
  };

  config = mkIf cfg.enable {
    hannes.reverseProxy.services.trailbase = {
      domain = cfg.domain;
      port = cfg.port;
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
          "--admin-address"
          "127.0.0.1:${toString cfg.adminPort}"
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
