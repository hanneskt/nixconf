{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.hannes.services.static;
in
{
  options.hannes.services.static = {
    enable = mkEnableOption "static file sharing using asfa";

    domain = mkOption {
      type = types.str;
      default = "static.klinckaert.be";
    };

    root = mkOption {
      type = types.path;
      default = "/var/www/static";
      description = "directory caddy serves";
    };
  };

  config = mkIf cfg.enable {
    users.users.static = {
      isSystemUser = true;
      group = "caddy";
      home = cfg.root;
      createHome = true;
      homeMode = "0750";
      shell = pkgs.bash;
      openssh.authorizedKeys.keys = config.users.users.hannes.openssh.authorizedKeys.keys;
    };

    # asfa uses at for auto-expiration
    services.atd = {
      enable = true;
      allowEveryone = true;
    };

    services.caddy.virtualHosts.${cfg.domain}.extraConfig = ''
      root * ${cfg.root}
      encode

      header {
        X-Content-Type-Options nosniff
        X-Robots-Tag "noindex, nofollow"
        Referrer-Policy no-referrer
      }

      # markdown as text
      @md path *.md *.markdown
      header @md >Content-Type "text/plain; charset=utf-8"

      file_server
    '';
  };
}
