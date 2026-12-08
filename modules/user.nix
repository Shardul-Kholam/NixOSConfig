{
    flake.modules.homeManager.user = { config, pkgs, ... }:

        let
            tmux-sessionizer = pkgs.writeShellApplication {
                name = "tmux-sessionizer";

                runtimeInputs = with pkgs; [
                    fd
                    fzf
                    gnused
                    tmux
                    coreutils
                ];

                text = ''
                    selected=$(
                        {
                            printf '%s\n' "$HOME/nixos"

                            fd --type d --max-depth 2 \
                                --exclude .git . "$HOME" 2>/dev/null || true
                        } | sed 's:/*$::' | sort -u | fzf --reverse || true
                    )

                    if [ -z "$selected" ]; then
                        exit 0
                    fi

                    name=$(basename "$selected" | tr '.: ' '___')

                    if ! tmux has-session -t "=$name" 2>/dev/null; then
                        tmux new-session -ds "$name" -c "$selected"
                    fi

                    if [ -n "''${TMUX:-}" ]; then
                        tmux switch-client -t "=$name"
                    else
                        tmux attach-session -t "=$name"
                    fi
                '';
            };

        in
        {
            # User identity
            home.username = "shard";
            home.homeDirectory = "/home/shard";
            home.stateVersion = "26.11";
            home.sessionPath = [ "$HOME/.local/bin" ];

            programs.home-manager.enable = true;

            # Shared volume
            home.file."Shared".source =
                config.lib.file.mkOutOfStoreSymlink "/mnt/shared";

            # Git
            programs.git = {
                enable = true;

                settings.user = {
                    name = "shard";
                    email = "shardul.kholam@gmail.com";
                };
            };

            # Zsh
            programs.zsh = {
                enable = true;
                enableCompletion = true;

                autosuggestion.enable = true;
                syntaxHighlighting.enable = true;

                defaultKeymap = "viins";

                initContent = ''
                    export KEYTIMEOUT=1
                '';

                shellAliases = {
                    rebuild =
                        "sudo nixos-rebuild switch --flake path:/home/shard/nixos#nixos";

                    update =
                        "nix flake update --flake path:/home/shard/nixos && sudo nixos-rebuild switch --flake path:/home/shard/nixos#nixos";
                };
            };

            # Tmux
            programs.tmux = {
                enable = true;

                prefix = "C-a";
                baseIndex = 1;
                escapeTime = 0;
                focusEvents = true;
                historyLimit = 50000;
                keyMode = "vi";
                mouse = true;

                customPaneNavigationAndResize = true;
                terminal = "tmux-256color";

                extraConfig = ''
                    set -g allow-passthrough on
                    set -ga terminal-overrides ",xterm-ghostty:Tc"
                    set -g renumber-windows on

                    bind | split-window -h -c "#{pane_current_path}"
                    bind - split-window -v -c "#{pane_current_path}"

                    bind -T copy-mode-vi v send -X begin-selection
                    bind -T copy-mode-vi y send -X copy-pipe-and-cancel "wl-copy"

                    bind f display-popup -E -w 70% -h 60% "${tmux-sessionizer}/bin/tmux-sessionizer"
                '';
            };

            # Directory navigation
            programs.zoxide = {
                enable = true;
                enableZshIntegration = true;
            };

            # Yazi
            programs.yazi = {
                enable = true;
                enableZshIntegration = true;
                shellWrapperName = "y";

                settings.mgr = {
                    ratio = [ 1 4 3 ];
                    sort_by = "natural";
                    sort_dir_first = true;
                    show_hidden = true;
                    show_symlink = true;
                };
            };

            # Ghostty
            programs.ghostty = {
                enable = true;
                enableZshIntegration = true;

                settings = {
                    font-family = "JuliaMono Nerd Font Mono";
                    font-size = 12;
                    font-feature = "calt, ss08, ss12, ss13, ss14";

                    window-decoration = false;
                    confirm-close-surface = false;
                };
            };

            # Direnv
            programs.direnv = {
                enable = true;
                enableZshIntegration = true;
                nix-direnv.enable = true;
            };

            # XDG user directories
            xdg.userDirs = {
                enable = true;
                createDirectories = true;
            };
        };
}
