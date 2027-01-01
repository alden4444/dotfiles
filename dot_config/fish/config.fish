if status is-interactive
    # Clear default greeting
    set -g fish_greeting

    # Starship custom prompt
    command -v starship &> /dev/null && starship init fish | source

    # Direnv + Zoxide
    command -v direnv &> /dev/null && direnv hook fish | source
    command -v zoxide &> /dev/null && zoxide init fish --cmd cd | source

    # Better ls
    command -v eza &> /dev/null && alias ls='eza --icons --group-directories-first -1'

    # Abbrs
    abbr lg 'lazygit'
    abbr gd 'git diff'
    abbr ga 'git add .'
    abbr gc 'git commit -am'
    abbr gl 'git log'
    abbr gs 'git status'
    abbr gst 'git stash'
    abbr gsp 'git stash pop'
    abbr gp 'git push'
    abbr gpl 'git pull'
    abbr gsw 'git switch'
    abbr gsm 'git switch main'
    abbr gb 'git branch'
    abbr gbd 'git branch -d'
    abbr gco 'git checkout'
    abbr gsh 'git show'

    abbr l 'ls'
    abbr ll 'ls -l'
    abbr la 'ls -a'
    abbr lla 'ls -la'

    abbr fish 'nvim .config/fish/config.fish'

    abbr nvm 'env SHARED_DIR=$HOME nix run ~/nixos-terminal-vm#nixosConfigurations.myvm.config.system.build.vm -- -nographic'

    # For jumping between prompts in foot terminal
    function mark_prompt_start --on-event fish_prompt
        echo -en "\e]133;A\e\\"
    end
end

# Fallback: auto-start Hyprland if logging in directly on TTY1 without greetd
if status is-login; and test -z "$WAYLAND_DISPLAY"; and test -z "$DISPLAY"; and test "$XDG_VTNR" = "1"
    set -gx XDG_CURRENT_DESKTOP Hyprland
    set -gx XDG_SESSION_TYPE wayland
    set -gx XDG_SESSION_DESKTOP Hyprland
    mkdir -p ~/.cache
    exec start-hyprland > ~/.cache/hyprland.log 2>&1
end
