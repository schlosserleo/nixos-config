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

  boot.kernelPackages = pkgs.linuxPackages_cachyos.extend (
    _: prev: {
      # The kernel set rebuilds these two with clang, where gnugrep fails its
      # tests. The modules only run them at build time.
      vmware = (prev.vmware.override { inherit (pkgs) gnugrep kmod; }).overrideAttrs (old: {
        # nixpkgs assumes gcc and the version of the running kernel.
        makeFlags =
          (old.makeFlags or [ ])
          ++ prev.kernelModuleMakeFlags
          ++ [ "VM_UNAME=${prev.kernel.modDirVersion}" ];
        # VMware's install target skips kbuild's, which signs the modules and
        # writes the .ko.cer files the module tree needs.
        installPhase = ''
          runHook preInstall
          for module in vmmon vmnet; do
            make -C ${prev.kernel.dev}/lib/modules/${prev.kernel.modDirVersion}/build \
              $makeFlags M="$PWD/$module-only" \
              INSTALL_MOD_PATH="$out" INSTALL_MOD_DIR=misc modules_install
          done
          runHook postInstall
        '';
      });
    }
  );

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
