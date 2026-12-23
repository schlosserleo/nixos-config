{ pkgs, ... }:
{
  services = {
    displayManager.gdm.enable = true;
    desktopManager.gnome.enable = true;
  };

  environment.gnome.excludePackages = with pkgs; [
    epiphany
  ];

  # GNOME ships no tray; Tuta Mail needs one.
  environment.systemPackages = [ pkgs.gnomeExtensions.appindicator ];
}
