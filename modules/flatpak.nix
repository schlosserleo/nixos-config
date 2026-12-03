{ pkgs, ... }:
{
  services.flatpak.enable = true;

  # Bazaar only shows what Flathub offers and NixOS ships no remotes; flatpak
  # adds whatever sits in remotes.d to the system installation on first use.
  environment.etc."flatpak/remotes.d/flathub.flatpakrepo".source = ./flathub.flatpakrepo;

  environment.systemPackages = [ pkgs.bazaar ];

  # Enabling flatpak pulls in GNOME Software, which Bazaar replaces.
  environment.gnome.excludePackages = [ pkgs.gnome-software ];
}
