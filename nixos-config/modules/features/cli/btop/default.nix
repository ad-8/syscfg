{
  flake.modules.homeManager.btop = {
    programs.btop = {
      enable = true;
      settings = {
        color_theme = "active";
        save_config_on_exit = false;
      };
    };
  };
}
