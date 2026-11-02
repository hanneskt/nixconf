{ modulesPath, ... }:
{
  imports = [
    "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"
  ];

  nixpkgs.hostPlatform = {
    system = "x86_64-linux";
  };

  security.sudo.wheelNeedsPassword = false;

  hannes.services.openssh.enable = true;

  boot.supportedFilesystems = [ "bcachefs" ];
}
