{ pkgs, ... }:
{
  imports = [
    ./airvpn.nix
    ./base.nix
    ./btrfs.nix
    ./flatpak.nix
    ./gnome.nix
  ];

  services.logind.settings.Login.HandleLidSwitch = "suspend";
  systemd.sleep.settings.Sleep = {
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  boot.kernelPackages = pkgs.linuxPackages_cachyos;

  services = {
    fwupd.enable = true;
    pcscd.enable = true;
    tailscale.enable = true;
  };

  # The client is 32-bit; a bare package has no i686 GL driver to load.
  programs.steam.enable = true;

  # Claude desktop downloads its own generic-linux claude-code builds.
  programs.nix-ld.enable = true;
}
