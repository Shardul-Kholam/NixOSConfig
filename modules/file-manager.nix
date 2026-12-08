{
    # NixOS: Thunar and filesystem integration
    flake.modules.nixos.file-manager = { pkgs, ... }: {
        programs.thunar = {
            enable = true;

            plugins = with pkgs; [
                thunar-archive-plugin
                thunar-volman
            ];
        };

        # Remote filesystems, trash and removable storage.
        # GVfs also enables UDisks2 and FUSE support.
        services.gvfs.enable = true;

        # File thumbnails and previews.
        services.tumbler.enable = true;

        # Archive manager used by the Thunar archive plugin.
        environment.systemPackages = [
            pkgs.file-roller
        ];
    };

    # Home Manager: user-level file access tools
    flake.modules.homeManager.file-manager = { pkgs, ... }: {
        home.packages = with pkgs; [
            openssh
            sshfs-fuse
        ];

        # Make Thunar the default GUI directory handler.
        xdg.mimeApps = {
            enable = true;

            defaultApplications = {
                "inode/directory" = [
                    "thunar.desktop"
                ];
            };
        };
    };
}
