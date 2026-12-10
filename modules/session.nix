{
    # NixOS: PAM authentication for Hyprlock
    flake.modules.nixos.session = { ... }: {
        security.pam.services.hyprlock = { };
        services.logind.settings.Login = {
            HandleLidSwitch = "suspend";
            HandleLidSwitchExternalPower = "suspend";
            HandleLidSwitchDocked = "ignore";
        };
    };

    # Home Manager: session utilities
    flake.modules.homeManager.session = { config, pkgs, ... }: {
        # Screen locker
        programs.hyprlock.enable = true;
        # Idle management
        services.hypridle.enable = true;
        # On-screen display
        services.swayosd = {
            enable = true;
            topMargin = 0.9;
        };

        # Clipboard history
        home.packages = [
            pkgs.cliphist
        ];

        # Clipboard watcher: text
        systemd.user.services.cliphist-text = {
            Unit = {
                Description = "Cliphist text clipboard watcher";
                PartOf = [ config.wayland.systemd.target ];
                After = [ config.wayland.systemd.target ];
            };

            Service = {
                Type = "simple";
                ExecStart =
                    "${pkgs.wl-clipboard}/bin/wl-paste --watch ${pkgs.cliphist}/bin/cliphist store";
                Restart = "on-failure";
            };

            Install = {
                WantedBy = [ config.wayland.systemd.target ];
            };
        };

        # Clipboard watcher: images
        systemd.user.services.cliphist-images = {
            Unit = {
                Description = "Cliphist image clipboard watcher";
                PartOf = [ config.wayland.systemd.target ];
                After = [ config.wayland.systemd.target ];
            };

            Service = {
                Type = "simple";
                ExecStart =
                    "${pkgs.wl-clipboard}/bin/wl-paste --type image --watch ${pkgs.cliphist}/bin/cliphist store";
                Restart = "on-failure";
            };

            Install = {
                WantedBy = [ config.wayland.systemd.target ];
            };
        };
    };
}
