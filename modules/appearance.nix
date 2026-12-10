{ inputs, ... }:

{
    flake.modules.homeManager.appearance = { config, pkgs, ... }: {
        imports = [
            inputs.catppuccin.homeModules.catppuccin
        ];

        # Global Catppuccin palette
        home.pointerCursor.enable = true;

        catppuccin = {
            enable = true;
            autoEnable = false;
            flavor = "frappe";
            accent = "mauve";

            gtk.icon = {
                enable = true;
                flavor = "frappe";
                accent = "mauve";
            };

            cursors = {
                enable = true;
                flavor = "frappe";
                accent = "mauve";
            };

            kvantum = {
                enable = true;
                flavor = "frappe";
                accent = "mauve";
            };
        };

        # GTK theme
        gtk = {
            enable = true;

            theme = {
                name = "catppuccin-frappe-mauve-standard";

                package = pkgs.catppuccin-gtk.override {
                    accents = [ "mauve" ];
                    size = "standard";
                    tweaks = [ ];
                    variant = "frappe";
                };
            };
        };

        # GTK 4 theme files
        xdg.configFile = {
            "gtk-4.0/assets".source =
                "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-4.0/assets";

            "gtk-4.0/gtk.css".source =
                "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-4.0/gtk.css";

            "gtk-4.0/gtk-dark.css".source =
                "${config.gtk.theme.package}/share/themes/${config.gtk.theme.name}/gtk-4.0/gtk-dark.css";
        };

        # Qt theme through Qt Configuration Tool and Kvantum
        qt = {
            enable = true;

            platformTheme.name = "qtct";
            style.name = "kvantum";

            qt5ctSettings.Appearance = {
                icon_theme = "Papirus-Dark";
                standard_dialogs = "xdgdesktopportal";
                style = "kvantum";
            };

            qt6ctSettings.Appearance = {
                icon_theme = "Papirus-Dark";
                standard_dialogs = "xdgdesktopportal";
                style = "kvantum";
            };
        };
    };
}
