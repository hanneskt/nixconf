{ ... }:
{
  imports = [
    ./pelican
    ./server

    ./auto-upgrade.nix
    ./common.nix
  ];
}
