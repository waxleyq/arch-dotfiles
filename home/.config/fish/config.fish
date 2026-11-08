if status is-interactive
    # Commands to run in interactive sessions can go here
    set -g fish_greeting ""
    alias ls='lsd'
    alias cat='bat'
    alias nv='nvim'
    fish_add_path ~/.local/bin
end
