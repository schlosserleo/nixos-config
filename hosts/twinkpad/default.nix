{
  lib,
  pkgs,
  user,
  ...
}:
let
  # Bracketed so the EC does not cycle the pack between 79 and 80 on the dock.
  chargeStart = 75;
  chargeEnd = 80;
  battery = "/sys/class/power_supply/BAT0";

  # linux-firmware 20261224 ships a WCN6855 image (3.6510.45) that never
  # leaves the boot loader on this card ("failed to power up mhi: -110"), and
  # the card then stays dead until a cold boot. This is 3.6510.41 from
  # 20261124. Drop the pin once NixOS/nixpkgs#608412 is fixed.
  wcn6855Firmware =
    pkgs.runCommand "ath11k-wcn6855-amss-20261124"
      {
        src = pkgs.fetchurl {
          url = "https://gitlab.com/kernel-firmware/linux-firmware/-/raw/20261124/ath11k/WCN6855/hw2.0/amss.bin";
          hash = "sha256-4Ssj3cS40tKhCmUaXW/c0A9g/K6ITSz12tF2JyEfzf0=";
        };
      }
      ''
        dir=$out/lib/firmware/ath11k/WCN6855
        install -Dm444 $src $dir/hw2.0/amss.bin
        # The card is hw2.1, which linux-firmware links to the hw2.0 image.
        mkdir $dir/hw2.1
        ln -s ../hw2.0/amss.bin $dir/hw2.1/amss.bin
      '';
in
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
  ];
  system.stateVersion = "26.05";

  swapDevices = [
    {
      device = "/swap/swapfile";
      size = 24 * 1024;
      priority = 0;
    }
  ];

  # First in the list wins over linux-firmware.
  hardware.firmware = lib.mkBefore [ wcn6855Firmware ];

  services.fprintd.enable = true;

  # Remote access, tailnet only. GNOME refuses RDP while the screen is locked;
  # SSH in and run `sudo loginctl unlock-sessions` first.
  services.tailscale.extraSetFlags = [ "--ssh" ];
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 3389 ];
  systemd.user.services.gnome-remote-desktop.wantedBy = [ "gnome-session.target" ];

  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;
  # Privileged helper virt-manager needs to pass USB devices through to VMs.
  virtualisation.spiceUSBRedirection.enable = true;
  virtualisation.vmware.host.enable = true;
  users.users.${user}.extraGroups = [
    "libvirtd"
    "adbusers"
    "kvm"
  ];

  environment.systemPackages = with pkgs; [
    android-studio
    android-tools
    nodejs
    ifuse
    libimobiledevice
  ];

  # iPad over USB: pairing and file sharing.
  services.usbmuxd.enable = true;

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="power_supply", KERNEL=="BAT0", ATTR{charge_control_start_threshold}="${toString chargeStart}", ATTR{charge_control_end_threshold}="${toString chargeEnd}"
    # Google Pixel USB debugging (uaccess grants immediate access without relogin)
    SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", MODE="0660", GROUP="adbusers", TAG+="uaccess"
  '';

  # udev sees no new device on resume, and the EC forgets the thresholds.
  powerManagement.resumeCommands = ''
    echo ${toString chargeStart} > ${battery}/charge_control_start_threshold
    echo ${toString chargeEnd} > ${battery}/charge_control_end_threshold
  '';

  home-manager.users.${user} =
    { lib, ... }:
    {
      dconf.settings = {
        "org/virt-manager/virt-manager/connections" = {
          autoconnect = [ "qemu:///system" ];
          uris = [ "qemu:///system" ];
        };

        "org/gnome/desktop/session".idle-delay = lib.hm.gvariant.mkUint32 900;

        "org/gnome/desktop/remote-desktop/rdp" = {
          enable = true;
          view-only = false;
          negotiate-port = false;
          tls-cert = "/home/${user}/.local/share/gnome-remote-desktop/rdp-tls.crt";
          tls-key = "/home/${user}/.local/share/gnome-remote-desktop/rdp-tls.key";
        };

        "org/gnome/settings-daemon/plugins/media-keys".screensaver = [ "<Super>l" ];

        "org/gnome/desktop/peripherals/touchpad" = {
          tap-to-click = true;
          two-finger-scrolling-enabled = true;
          disable-while-typing = true;
        };
      };
    };
}
