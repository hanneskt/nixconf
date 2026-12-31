{
  pkgs,
  config,
  lib,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  boot = {
    supportedFilesystems = [ "bcachefs" ];

    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 5;
      };
      efi.canTouchEfiVariables = true;
    };
  };

  services.tailscale = {
    enable = true;
    disableUpstreamLogging = true;
  };

  fileSystems."/mnt/storage" = {
    device = "UUID=17795ea9-d422-4e2d-8ace-4c3281cce0a9";
    fsType = "bcachefs";
    options = [
      "nofail"
    ];
  };

  # remove if the serivce is removed uptream, or bcachefs is encrypted
  systemd.services."unlock-bcachefs-mnt-storage" = {
    enable = false;
    requiredBy = lib.mkForce [ ];
  };

  nixpkgs.config.allowUnfree = true;
  hannes.services = {
    openssh.enable = true;
    adguardhome.enable = true;
    oxicloud.enable = true;
    paperless.enable = false;
    immich.enable = true;
    trailbase.enable = true;
  };

  networking.firewall.allowedTCPPorts = [
    config.hannes.services.immich.port
  ];

  environment.systemPackages = [ pkgs.bcachefs-tools ];

  hannes.autoUpgrade.enable = true;

  security.sudo.wheelNeedsPassword = false;

  system.stateVersion = "26.11";
}
