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

  nix.settings = {
    # Prebuilt Stamp and its private EDS stack, published by stamp-flake's CI.
    extra-substituters = [ "https://git.twinkspace.org/Leo/stamp-flake/raw/branch/cache" ];
    extra-trusted-public-keys = [ "stamp-flake-1:eyU33h3KtICUPsiyHG32k1iyF4ku5NbXPJElc1MisgA=" ];
  };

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
