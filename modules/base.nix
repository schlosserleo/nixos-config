# What every host needs, desktop or not. The full desktop is common.nix.
{
  lib,
  pkgs,
  user,
  ...
}:
{
  imports = [ ./users.nix ];

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };

  console.keyMap = "neoqwertz";
  time.timeZone = "Europe/Berlin";

  # dconf covers the GNOME session; this is the greeter and the console.
  services.xserver.xkb = {
    layout = "de";
    variant = "neo_qwertz";
  };

  i18n.extraLocaleSettings = {
    LC_TIME = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
  };

  boot = {
    kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "vm.watermark_boost_factor" = 0;
      "vm.watermark_scale_factor" = 125;
    };
    tmp.cleanOnBoot = true;
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = lib.mkDefault 10;
      };
      efi.canTouchEfiVariables = true;
    };
  };

  nixpkgs.config.allowUnfree = true;

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      # Prebuilt cheese and Stamp, published by nix-cache's CI.
      extra-substituters = [ "https://git.twinkspace.org/Leo/nix-cache/raw/branch/cache" ];
      extra-trusted-public-keys = [ "twinkspace-1:k0uIf8dvLghg2BKqtzv6xSriiWiAzTUNf9ZBZxgVh4I=" ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    optimise.automatic = true;
  };

  environment.systemPackages = with pkgs; [
    git
    neovim
  ];

  programs.nh = {
    enable = true;
    flake = "/home/${user}/Projects/nixos-config";
  };
}
