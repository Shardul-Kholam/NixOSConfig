{
    # NixOS: NetworkManager tray applet
    flake.modules.nixos.controls = { ... }: {
        security.polkit = {
            enable = true;
            enablePkexecWrapper = true;
        };

        programs.nm-applet = {
            enable = true;
            indicator = true;
        };
    };

    # Home Manager: GUI control applications
    flake.modules.homeManager.controls = { pkgs, ... }: {
        home.packages = with pkgs; [
            pavucontrol
            mission-center
        ];
    };
}
