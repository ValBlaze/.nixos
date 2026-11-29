{
  pkgs,
  ...
}:

{
  environment.systemPackages = with pkgs; [
    # nautilus
    # seahorse
    # gnome-calculator
    # gnome-clocks
    # gnome-tweaks
  ];

  services.displayManager.gdm.enable = false;
  services.desktopManager.gnome.enable = false;

  programs.dconf.profiles.gdm.databases = [
    {
      settings = {
        "org/gnome/desktop/peripherals/mouse" = {
          accel-profile = "flat";
        };
      };
    }
  ];
}
