{
  flake.modules.nixos.secret-service =
    { pkgs, ... }:
    {
      services.gnome.gnome-keyring.enable = true;
      # Use Seahorse to set Login as the default keyring. Its password must
      # match the user password for automatic unlocking from a TTY login.
      programs.seahorse.enable = true;
      environment.systemPackages = [ pkgs.libsecret ];
    };

  flake.modules.homeManager.secret-service =
    { pkgs, ... }:
    {
      # https://wiki.nixos.org/wiki/Secret_Service
      services.gnome-keyring.enable = true;
      home.packages = [ pkgs.gcr ]; # Provides org.gnome.keyring.SystemPrompter
    };
}
