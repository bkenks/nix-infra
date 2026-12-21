{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
  ];
  networking.hostName = "000-0jw";
  nixpkgs.hostPlatform = "x86_64-linux";
  system.stateVersion = "26.11";
}
