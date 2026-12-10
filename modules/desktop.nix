{
    # NixOS desktop configuration
    flake.modules.nixos.desktop = { pkgs, ... }: {

        # Hyprland
        programs.hyprland = {
            enable = true;
            withUWSM = true;
            xwayland.enable = true;
        };

        # Login manager
        services.greetd = {
            useTextGreeter = true;
            enable = true;

            settings = {
                default_session = {
                    command =
                        "${pkgs.tuigreet}/bin/tuigreet --time --cmd 'uwsm start hyprland-uwsm.desktop'";

                    user = "greeter";
                };
            };
        };

        # Graphics
        hardware.graphics.enable = true;

        # Audio
        services.pulseaudio.enable = false;

        security.rtkit.enable = true;

        services.pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
        };

        # Bluetooth
        hardware.bluetooth = {
            enable = true;
            powerOnBoot = true;
        };

        services.blueman.enable = true;

        # Desktop portals
        xdg.portal = {
            enable = true;
            extraPortals = [
                pkgs.xdg-desktop-portal-gtk
            ];
        };
    };

    # Home Manager desktop configuration
    flake.modules.homeManager.desktop = { config, ... }: {

        # Notifications
        services.swaync.enable = true;

        # Polkit authentication
        services.hyprpolkitagent.enable = true;

        # Wallpaper
        services.hyprpaper.enable = true;

        # Existing Hyprland configuration
        xdg.configFile."hypr".source =
            config.lib.file.mkOutOfStoreSymlink
                "${config.home.homeDirectory}/nixos/configs/hypr";
        xdg.configFile."waybar".source =
            config.lib.file.mkOutOfStoreSymlink
                "${config.home.homeDirectory}/nixos/configs/waybar";
    };
}
