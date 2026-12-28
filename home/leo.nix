{ pkgs, inputs, ... }:
{
  imports = [
    ./console.nix
    ./dconf.nix
  ];

  home = {
    stateVersion = "26.05";
    packages = with pkgs; [
      claude-code
      claude-desktop
      antigravity-ide
      antigravity-hub
      antigravity-cli
      antigravity-acp
      inputs.nix-cache.packages.${pkgs.stdenv.hostPlatform.system}.cheese-chess
      fastfetch
      ripgrep
      helium
      tutanota-desktop
      inputs.nix-cache.packages.${pkgs.stdenv.hostPlatform.system}.stamp
      signal-desktop
      yubioath-flutter
      python3
      tealdeer
      obsidian
      yt-dlp
      ffmpeg
      libreoffice
      # MCP server for Claude, started by .mcp.json in the project. The token
      # stays out of the Nix store, see README.
      (writeShellApplication {
        name = "forgejo-mcp-twinkspace";
        runtimeInputs = [ forgejo-mcp ];
        text = ''
          token_file="''${XDG_CONFIG_HOME:-$HOME/.config}/forgejo-mcp/token"
          if [ ! -s "$token_file" ]; then
            echo "forgejo-mcp-twinkspace: no token in $token_file" >&2
            exit 1
          fi
          FORGEJO_ACCESS_TOKEN="$(<"$token_file")"
          export FORGEJO_ACCESS_TOKEN
          export FORGEJO_URL="https://git.twinkspace.org"
          exec forgejo-mcp --transport stdio
        '';
      })
    ];
  };

  xdg = {
    enable = true;
    terminal-exec = {
      enable = true;
      settings.default = [ "org.gnome.Console.desktop" ];
    };

    mimeApps = {
      enable = true;
      defaultApplications = {
        "x-scheme-handler/mailto" = "tutanota-desktop.desktop";
        "x-scheme-handler/tuta" = "tutanota-desktop.desktop";
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
      };
    };

    # Tuta writes its own entry at startup pointing at the unpacked AppImage,
    # and ~/.local/share shadows the packaged one, breaking mailto.
    dataFile."applications/tutanota-desktop.desktop".source =
      "${pkgs.tutanota-desktop}/share/applications/tutanota-desktop.desktop";

    # -a starts it hidden.
    configFile."autostart/tutanota-desktop.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Tuta Mail
      Comment=Tuta Mail background service
      Exec=${pkgs.tutanota-desktop}/bin/tutanota-desktop -a
      Icon=tutanota-desktop
      Terminal=false
      StartupNotify=false
      X-GNOME-Autostart-enabled=true
    '';
  };

  services = {
    gpg-agent = {
      enable = true;
      pinentry.package = pkgs.pinentry-gnome3;
      extraConfig = ''
        allow-loopback-pinentry
      '';
    };
  };

  programs = {
    starship = {
      enable = true;
      presets = [ "nerd-font-symbols" ];
      enableFishIntegration = true;
      enableTransience = true;
      settings.add_newline = false;
    };

    fish = {
      enable = true;
      interactiveShellInit = ''
        set fish_greeting
      '';
    };

    git = {
      enable = true;
      settings = {
        user = {
          name = "Leo Schlosser";
          email = "leoschlosser@tutamail.com";
        };
        color.ui = true;
        init.defaultBranch = "main";
        core.editor = "nvim";
        pull.rebase = true;
      };
      signing = {
        key = "3FBCCD34E0CB2CE67A71B241F7155193AF248B6A";
        signByDefault = true;
      };
    };

    ssh =
      let
        # tailnet name, public v4/v6 and public DNS name of the same box
        twinkspace = "twinkspace,twinkspace.*.ts.net,178.104.253.143,2a01:4f8:1c18:ee0d::1,ssh.twinkspace.org";
      in
      {
        enable = true;
        enableDefaultConfig = false;
        # sshd (22) and forgejo (2222) share these names and ssh_config
        # can't match on port, hence the exec.
        settings = {
          forgejo = {
            header = ''Match host ${twinkspace} exec "test %p = 2222"'';
            User = "git";
            IdentityFile = "~/.ssh/id_rsa_forgejo";
            IdentitiesOnly = true;
          };
          twinkspace = {
            header = ''Match host ${twinkspace} exec "test %p != 2222"'';
            IdentityFile = "~/.ssh/id_twinkspace";
            IdentitiesOnly = true;
          };
        };
      };

    neovim = {
      enable = true;
      defaultEditor = true;
      extraPackages = with pkgs; [
        nixd
        nixfmt
        lua-language-server
        basedpyright
        ruff
        # nvim-treesitter builds parsers with these.
        tree-sitter
        gcc
      ];
      sideloadInitLua = true;
    };

    gpg = {
      enable = true;
      publicKeys = [
        {
          source = ./gpgpub.key;
          trust = "ultimate";
        }
      ];
      scdaemonSettings = {
        disable-ccid = true;
        pcsc-shared = true;
      };
    };
  };
}
