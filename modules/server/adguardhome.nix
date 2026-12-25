{
  config,
  lib,
  ...
}:

with lib;
let
  cfg = config.hannes.services.adguardhome;
in
{
  options.hannes.services.adguardhome = {
    enable = mkEnableOption "AdGuard Home";

    port = mkOption {
      type = types.port;
      default = 41583;
      description = "web UI port (only reachable over tailscale)";
    };
  };

  config = mkIf cfg.enable {
    services.adguardhome = {
      enable = true;
      host = "0.0.0.0";
      port = cfg.port;
      # keep changes made in the web UI, nix settings are merged on top
      mutableSettings = true;

      settings = {
        dns = {
          bind_hosts = [ "0.0.0.0" ];
          port = 53;
          upstream_dns = [
            "https://dns.quad9.net/dns-query"
            "https://cloudflare-dns.com/dns-query"
          ];
          bootstrap_dns = [
            "9.9.9.9"
            "1.1.1.1"
          ];
        };

        filtering = {
          protection_enabled = true;
          filtering_enabled = true;
        };

        filters = [
          {
            enabled = true;
            id = 1;
            name = "AdGuard DNS filter";
            url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt";
          }
          {
            enabled = true;
            id = 2;
            name = "AdAway Default Blocklist";
            url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_2.txt";
          }
        ];
      };
    };

    # only reachable over tailscale, nothing is exposed publicly
    networking.firewall.interfaces.tailscale0 = {
      allowedTCPPorts = [
        53
        cfg.port
      ];
      allowedUDPPorts = [ 53 ];
    };
  };
}
