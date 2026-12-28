{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ../../modules/plasma.nix
  ];
  system.stateVersion = "26.05";

  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;

  documentation.enable = false;
}
