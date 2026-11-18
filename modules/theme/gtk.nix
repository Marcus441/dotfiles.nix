_: {
  flake.modules.homeManager.wayland = { pkgs, ... }: {
    gtk = {
      enable = true;

      theme = {
        name = "adw-gtk3-dark";
        package = pkgs.adw-gtk3;
      };

      colorScheme = "dark";
      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.papirus-icon-theme;
      };

      font = {
        name = "Inter";
        size = 11;
        package = pkgs.inter;
      };

      gtk4.theme = null;
    };

    dconf = {
      enable = true;
      settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
    };
  };

  flake.modules.nixos.wayland = {
    programs.dconf.enable = true;
  };
}
