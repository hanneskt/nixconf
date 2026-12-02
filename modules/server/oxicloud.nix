{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.hannes.services.oxicloud;
  secretEnv = "oxicloud.env";
  storageDir = "/mnt/storage/oxicloud";
in
{
  options.hannes.services.oxicloud = {
    enable = mkEnableOption "OxiCloud";

    domain = mkOption {
      type = types.str;
      default = "cloud.klinckaert.be";
    };

    port = mkOption {
      type = types.port;
      default = 51495;
    };
  };

  config = mkIf cfg.enable {
    age.secrets.${secretEnv}.file = "${inputs.self}/secrets/${secretEnv}.age";

    hannes.reverseProxy.services.oxicloud = {
      domain = cfg.domain;
      port = cfg.port;
    };

    users.users.oxicloud = {
      isSystemUser = true;
      group = "oxicloud";
      uid = 991;
    };
    users.groups.oxicloud.gid = 988;

    services.postgresql = {
      enable = true;
      ensureDatabases = [ "oxicloud" ];
      ensureUsers = [
        {
          name = "oxicloud";
          ensureDBOwnership = true;
        }
      ];
    };

    systemd.tmpfiles.rules = [
      "d ${storageDir} 0750 oxicloud oxicloud - -"
    ];

    systemd.services.oxicloud = {
      description = "OxiCloud self-hosted cloud storage";
      after = [
        "network.target"
        "postgresql.service"
      ];
      requires = [ "postgresql.service" ];
      wantedBy = [ "multi-user.target" ];

      environment = {
        OXICLOUD_SERVER_HOST = "0.0.0.0";
        OXICLOUD_SERVER_PORT = toString cfg.port;
        OXICLOUD_BASE_URL = "https://${cfg.domain}";
        OXICLOUD_STORAGE_PATH = storageDir;
        OXICLOUD_DB_CONNECTION_STRING = "postgres:///oxicloud?host=/run/postgresql";

        OXICLOUD_EXPOSE_SYSTEM_USERS = "false";

        OXICLOUD_OIDC_ENABLED = "true";
        OXICLOUD_OIDC_ISSUER_URL = "https://${config.hannes.services.pocket-id.domain}";
        OXICLOUD_OIDC_CLIENT_ID = "e4932dba-ac7d-4710-80c9-b55cbaa1811e";
        OXICLOUD_OIDC_REDIRECT_URI = "https://${cfg.domain}/api/auth/oidc/callback";
        OXICLOUD_OIDC_FRONTEND_URL = "https://${cfg.domain}";
        OXICLOUD_OIDC_PROVIDER_NAME = "PocketID";
        OXICLOUD_OIDC_AUTO_PROVISION = "true";
        OXICLOUD_OIDC_SCOPES = "openid profile email groups";
        OXICLOUD_OIDC_ADMIN_GROUPS = "admin";

        OXICLOUD_AUTH_METHODS = "oidc";
      };

      serviceConfig = {
        ExecStart = getExe pkgs.oxicloud;
        EnvironmentFile = config.age.secrets.${secretEnv}.path;
        User = "oxicloud";
        Group = "oxicloud";
        WorkingDirectory = storageDir;
        Restart = "on-failure";
        RestartSec = "10s";
      };
    };
  };
}
