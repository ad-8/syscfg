{
  # Opt-in XFCE desktop on X11 for virtual machines or other hosts.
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
