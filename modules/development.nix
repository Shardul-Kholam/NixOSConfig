{
    flake.modules.homeManager.development = { config, pkgs, ... }: {

        home.packages = with pkgs; [
            # Editor
            emacs
            neovim

            # Browsers
            firefox
            nyxt

            # Development
            gcc
            gnumake
            tree-sitter

            # Language servers
            nixd
            lua-language-server
            tinymist
            bash-language-server

            # Screenshots
            grim
            slurp

            # Media and documents
            ffmpeg
            _7zz
            p7zip
            libnotify
            unzip
            wget
            poppler-utils
            resvg
            imagemagick
        ];

        xdg.configFile."nvim".source =
            config.lib.file.mkOutOfStoreSymlink
                "${config.home.homeDirectory}/nixos/configs/nvim";
    };
}
