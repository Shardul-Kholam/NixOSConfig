{ config, pkgs, ... }:

let
    juliamono-nerd-font = pkgs.runCommandLocal "juliamono-nerd-font" { } ''
        mkdir -p $out/share/fonts/truetype $out/share/fonts/opentype
        find ${./fonts/juliamono-nerd} -type f -iname "*.ttf" -exec cp {} $out/share/fonts/truetype/ \;
        find ${./fonts/juliamono-nerd} -type f -iname "*.otf" -exec cp {} $out/share/fonts/opentype/ \;
    '';
in
{
    imports = [
        ./hardware-configuration.nix
    ];
    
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

    # Bootloader
    boot.loader.systemd-boot = {
        enable = true;
        configurationLimit = 3;
    };
    boot.loader.efi.canTouchEfiVariables = true;

    # Networking
    networking.hostName = "nixos";
    networking.networkmanager = {
        enable = true;
        plugins = [pkgs.networkmanager-openvpn];
    };

    # Time & Locale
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

    # Nix settings & automatic garbage collection
    nixpkgs.config.allowUnfree = true;

    nix.settings = {
        experimental-features = [ "nix-command" "flakes" ];
        keep-outputs = true;
        keep-derivations = true;
    };

    nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 14d";
    };

    # User & shell
    programs.zsh.enable = true;

    users.users.shard = {
        isNormalUser = true;
        description = "Shardul Mahendra Kholam";
        extraGroups = [ "networkmanager" "wheel" ];
        shell = pkgs.zsh;
    };

    # Desktop & login manager
    programs.hyprland = {
        enable = true;
        withUWSM = true;
        xwayland.enable = true;
    };

    services.greetd = {
        enable = true;
        settings = {
            default_session = {
                command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd 'uwsm start hyprland-uwsm.desktop'";
                user = "greeter";
            };
        };
    };
    
    services.openvpn.servers.clg = {
        config = ''
            config /etc/openvpn/linux.ovpn 
            auth-user-pass /etc/openvpn/auth.txt
        '';
        updateResolvConf = true;
        autoStart = false;
    };

    # Environment variables
    environment.sessionVariables.NIXOS_OZONE_WL = "1";
    environment.variables.EDITOR = "nvim";

    # System packages
    environment.systemPackages = with pkgs; [
        # Core & Hyprland essentials
        git
        rofi
        waybar
        wl-clipboard

        # Terminal utilities
        neovim
        ripgrep
        fd
        fzf
        jq

        # Documents & data
        typst
        pandoc
        visidata

        # Browsers
        nyxt
        firefox

        # Hardware & desktop controls (TUI/CLI)
        brightnessctl
        playerctl
        wiremix
        bluetui

        xdg-user-dirs
    ];

    # Kernel-level key remapping via Kanata
    hardware.uinput.enable = true;

    services.kanata = {
        enable = true;
        # Swap to pkgs.kanata-with-cmd later if you want (cmd ...) shell hooks
        package = pkgs.kanata;

        keyboards.default = {
            # Leave `devices` unset to intercept all keyboards, or pin specific
            # /dev/input/by-path/... entries (useful if you later plug in a QMK board)
            port = 5829; # Optional TCP IPC socket for external scripts/compositor hooks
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

    # Graphics, Audio (PipeWire), & Bluetooth
    hardware.graphics.enable = true;

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
    };

    hardware.bluetooth = {
        enable = true;
        powerOnBoot = true;
    };

    # Desktop portals (Hyprland module already adds xdg-desktop-portal-hyprland)
    xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    };

    # Fonts & system defaults
    fonts = {
        packages = with pkgs; [
            juliamono-nerd-font
            noto-fonts
            noto-fonts-color-emoji
        ];
        fontconfig.defaultFonts = {
            monospace = [ "JuliaMono Nerd Font Mono" "JuliaMono Nerd Font" ];
            sansSerif = [ "Noto Sans" ];
            emoji = [ "Noto Color Emoji" ];
        };
    };

    services.power-profiles-daemon.enable = true;

    # Do not change this value after initial installation
    system.stateVersion = "26.11";
}
