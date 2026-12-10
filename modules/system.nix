{
    flake.modules.nixos.system = { config, pkgs, ... }:

        let
            juliamono-nerd-font = pkgs.runCommandLocal
                "juliamono-nerd-font"
                { }
                ''
                    mkdir -p $out/share/fonts/truetype
                    mkdir -p $out/share/fonts/opentype

                    find ${../fonts/juliamono-nerd} \
                        -type f -iname "*.ttf" \
                        -exec cp {} $out/share/fonts/truetype/ \;

                    find ${../fonts/juliamono-nerd} \
                        -type f -iname "*.otf" \
                        -exec cp {} $out/share/fonts/opentype/ \;
                '';
        in
        {
            # Bootloader
            boot.loader.systemd-boot = {
                enable = true;
                configurationLimit = 10;
            };

            boot.loader.efi.canTouchEfiVariables = true;
            boot.initrd.kernelModules = [ "i915" ];
            boot.blacklistedKernelModules = [ "xe" ];

            # AppImage support
            programs.appimage = {
                enable = true;
                binfmt = true;
            };

            # Networking
            networking.hostName = "nixos";

            networking.networkmanager = {
                enable = true;
                plugins = [
                    pkgs.networkmanager-openvpn
                ];
            };

            # Shared Windows / NixOS data volume
            fileSystems."/mnt/shared" = {
                device = "/dev/disk/by-uuid/2014D8AE14D887E4";
                fsType = "ntfs3";

                options = [
                    "uid=1000"
                    "gid=100"
                    "fmask=0137"
                    "dmask=0027"
                    "nofail"
                    "noauto"
                    "x-systemd.automount"
                    "x-gvfs-show"
                ];
            };

            # Time and locale
            time.timeZone = "Asia/Kolkata";

            i18n.defaultLocale = "en_IN";

            i18n.extraLocaleSettings = {
                LC_ADDRESS = "en_IN";
                LC_IDENTIFICATION = "en_IN";
                LC_MEASUREMENT = "en_IN";
                LC_MONETARY = "en_IN";
                LC_NAME = "en_IN";
                LC_NUMERIC = "en_IN";
                LC_PAPER = "en_IN";
                LC_TELEPHONE = "en_IN";
                LC_TIME = "en_IN";
            };

            # Keyboard layout
            services.xserver.xkb = {
                layout = "us";
                variant = "";
            };

            # Nix settings
            nixpkgs.config.allowUnfree = true;

            nix.settings = {
                experimental-features = [
                    "nix-command"
                    "flakes"
                ];

                keep-outputs = true;
                keep-derivations = true;
            };

            nix.gc = {
                automatic = true;
                dates = "weekly";
                options = "--delete-older-than 14d";
            };

            # User and shell
            programs.zsh.enable = true;

            users.users.shard = {
                isNormalUser = true;
                description = "Shardul Mahendra Kholam";

                extraGroups = [
                    "networkmanager"
                    "wheel"
                ];

                shell = pkgs.zsh;
            };

            # Environment variables
            environment.sessionVariables.NIXOS_OZONE_WL = "1";
            environment.variables.EDITOR = "emacs";

            # System packages
            environment.systemPackages = with pkgs; [
                git

                # Desktop essentials
                rofi
                waybar
                wl-clipboard

                # Terminal utilities
                ripgrep
                fd
                fzf
                jq

                # Documents and data
                typst
                pandoc
                visidata

                # Hardware controls
                brightnessctl
                playerctl
                wiremix

                xdg-user-dirs
            ];

            # Kanata
            hardware.uinput.enable = true;

            services.kanata = {
                enable = true;
                package = pkgs.kanata;

                keyboards.default = {
                    port = 5829;

                    extraDefCfg = ''
                        process-unmapped-keys yes
                    '';

                    config = ''
                        (defsrc
                            caps
                        )

                        (defvar
                            tap-time 200
                            hold-time 200
                        )

                        (defalias
                            escctrl (tap-hold-press $tap-time $hold-time esc lctl)
                        )

                        (deflayer base
                            @escctrl
                        )
                    '';
                };
            };

            # OpenVPN
            services.openvpn.servers.clg = {
                config = ''
                    config /etc/openvpn/linux.ovpn
                    auth-user-pass /etc/openvpn/auth.txt
                '';

                updateResolvConf = true;
                autoStart = false;
            };

            # Fonts
            fonts.packages = with pkgs; [
                juliamono-nerd-font
                noto-fonts
                noto-fonts-color-emoji
            ];

            fonts.fontconfig.defaultFonts = {
                monospace = [
                    "JuliaMono Nerd Font Mono"
                    "JuliaMono Nerd Font"
                ];

                sansSerif = [
                    "Noto Sans"
                ];

                emoji = [
                    "Noto Color Emoji"
                ];
            };

            # Power management
            services.power-profiles-daemon.enable = true;

            # Do not change this value after initial installation
            system.stateVersion = "26.11";
        };
}
