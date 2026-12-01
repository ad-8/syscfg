{
  # Opt-in X11 + XFCE + LightDM fallback, kept for games that don't run on Wayland.
  # NOTE: enabling this reinstates a display manager and graphical.target, which pauses
  # the tty1-launch Wayland workflow. Default-off; the clean Wayland + tty1 setup is
  # the normal state.
  flake.modules.nixos.xfce-x11 = {
    services.xserver = {
      enable = true;
      autoRepeatDelay = 200;
      autoRepeatInterval = 35;
      desktopManager = {
        xterm.enable = false;
        xfce.enable = true;
      };
    };
    services.displayManager.defaultSession = "xfce";
  };
}
