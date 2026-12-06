{ user, ... }:
let
  monitors = ./monitors.xml;
in
{
  # mutter replaces the symlink with a regular file whenever it saves a new
  # layout, which would otherwise block activation.
  home-manager.users.${user}.xdg.configFile."monitors.xml" = {
    source = monitors;
    force = true;
  };

  # GDM's copy: the greeter has no XDG_CONFIG_DIRS, so glib falls back to
  # /etc/xdg, and its own ~/.config is a tmpfs.
  environment.etc."xdg/monitors.xml".source = monitors;
}
