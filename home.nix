{ config, pkgs, ... }:

let
    home-manager = builtins.fetchTarball {
        url = "https://github.com/nix-community/home-manager/archive/release-25.11.tar.gz";
    };

in

{
    imports = [
        (import "${home-manager}/nixos")
    ];

    home-manager.users.dddevnull = {

        # This should be the same value as `system.stateVersion` in
        # your `configuration.nix` file.
        home.stateVersion = "25.11";

        home.file = {
            # include a single config file
                ".bashrc".source                        = ./sources/bashrc.sh;
                ".Xmodmap".source                       = ./sources/xmodmap.conf;
                ".config/spectrwm/spectrwm.conf".source = ./sources/spectrwm.conf;
                ".scripts/baraction.sh".source          = ./sources/baraction.sh;
                ".vimrc".source                         = ./sources/vimrc.conf;
                ".Xresources".source                    = ./sources/xresources.conf;


                # include directory (creates .local/bin and copies sources/scripts there
                #".local/bin" = {
                #    source = ./sources/scripts;
                #    recursive = true;
                #};

                # include file directly
            ".foorc" = {
            text = ''
                test world!
            '';
            };
        };

#        home.packages = with pkgs; [
#            kitty
#        ];


        programs.zsh = {
            enable = true;
            enableCompletion = true;
            autosuggestion.enable = true;
            syntaxHighlighting.enable = true;
        };

        programs.readline = {
            enable = true;

            variables = {
                editing-mode = "vi";
                show-mode-in-prompt = "on";
                show-all-if-ambiguous = "on";
                colored-stats = "on";
                colored-completion-prefix = "on";
                menu-complete-display-prefix = "on";
            };

            extraConfig = ''
                $if term=linux
                  set vi-ins-mode-string \1\e[?0c\2
                  set vi-cmd-mode-string \1\e[?8c\2
                $else
                  set vi-ins-mode-string \1\e[6 q\2
                  set vi-cmd-mode-string \1\e[2 q\2
                $endif

                $if mode=vi
                  set keymap vi-command
                  j: history-search-forward
                  k: history-search-backward
                  set keymap vi-insert
                  Control-l: clear-screen
                $endif
            '';
        };

    };
}
