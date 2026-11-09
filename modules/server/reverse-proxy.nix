{
  inputs,
  config,
  lib,
  ...
}:

with lib;
let
  cfg = config.hannes.reverseProxy;

  serviceType = types.submodule {
    options = {
      enable = mkOption {
        type = types.bool;
        default = true;
        description = "reverse-proxy this service";
      };

      domain = mkOption {
        type = types.str;
        description = "full domain name to revprox";
      };

      port = mkOption {
        type = types.port;
        description = "the port of the service which caddy connects to";
      };

      host = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "null = auto: proxy machine or tailscale hostname";
      };

      blockedPaths = mkOption {
        type = types.listOf types.str;
        default = [ ];
        example = [ "/_/admin*" ];
      };

      status = mkOption {
        type = types.bool;
        default = true;
        description = "Show on status page";
      };
    };
  };

  endpoints = flatten (
    mapAttrsToList (
      machineName: sys:
      mapAttrsToList (svcName: svc: {
        inherit machineName svc;
        name = svcName;
      }) sys.config.hannes.reverseProxy.services
    ) inputs.self.nixosConfigurations
  );

  upstream =
    e:
    if e.svc.host != null then
      e.svc.host
    else if e.machineName == config.networking.hostName then
      "127.0.0.1"
    else
      e.machineName;
in
{
  options.hannes.reverseProxy = {
    isProxy = mkEnableOption "serve all revprox services on this machine";

    services = mkOption {
      type = types.attrsOf serviceType;
      default = { };
      description = "which services to revprox";
    };

    endpoints = mkOption {
      type = types.listOf types.attrs;
      internal = true;
      description = "revprox entries for every machine";
    };
  };

  config = mkMerge [
    {
      hannes.reverseProxy.endpoints = endpoints;

      assertions =
        let
          byPort = groupBy (s: toString s.port) (
            mapAttrsToList (name: svc: {
              inherit name;
              inherit (svc) port;
            }) (filterAttrs (_: svc: svc.enable) cfg.services)
          );
          clashes = filterAttrs (_: svcs: length svcs > 1) byPort;
        in
        [
          {
            assertion = clashes == { };
            message =
              "hannes.reverseProxy: duplicate ports on ${config.networking.hostName}: "
              + concatStringsSep "; " (
                mapAttrsToList (port: svcs: "${port} (${concatMapStringsSep ", " (s: s.name) svcs})") clashes
              );
          }
        ];
    }

    (mkIf cfg.isProxy {
      services.caddy = {
        enable = true;
        virtualHosts = listToAttrs (
          map (e: {
            name = e.svc.domain;
            value.extraConfig = ''
              ${optionalString (e.svc.blockedPaths != [ ]) ''
                @blocked path ${concatStringsSep " " e.svc.blockedPaths}
                respond @blocked 404
              ''}
              reverse_proxy ${upstream e}:${toString e.svc.port}
            '';
          }) (filter (e: e.svc.enable) endpoints)
        );
      };
    })
  ];
}
