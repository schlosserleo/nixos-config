# Plasma with a terminal and a file manager, and none of the other KDE apps.
{ config, pkgs, ... }:
let
  xkb = config.services.xserver.xkb;
in
{
  services = {
    desktopManager.plasma6 = {
      enable = true;
      enableQt5Integration = false;
    };
    displayManager.plasma-login-manager.enable = true;

    # On by default with Plasma.
    fwupd.enable = false;
    geoclue2.enable = false;
    orca.enable = false;
    power-profiles-daemon.enable = false;
    speechd.enable = false;
  };

  hardware.bluetooth.enable = false;
  programs.kde-pim.enable = false;

  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    ark
    aurorae
    baloo-widgets
    dolphin-plugins
    elisa
    ffmpegthumbs
    gwenview
    kate
    khelpcenter
    krdp
    ktexteditor
    okular
    plasma-browser-integration
    plasma-keyboard
    plasma-workspace-wallpapers
    qrca
    qtvirtualkeyboard
    spectacle
    union
  ];

  # KWin takes its layout from here, not from services.xserver.xkb.
  environment.etc."xdg/kxkbrc".text = ''
    [Layout]
    Use=true
    LayoutList=${xkb.layout}
    VariantList=${xkb.variant}
  '';
}
