# Commands to run in interactive sessions can go here
if status is-interactive
    # No greeting
    set fish_greeting
    # Use starship
    function starship_transient_prompt_func
        starship module character
    end
    if test "$TERM" != "linux"
        starship init fish | source
        enable_transience
    end
    
    # Colors
    if isatty stdout; and not set -q KITTY_WINDOW_ID; and test -f ~/.local/state/quickshell/user/generated/terminal/sequences.txt
        cat ~/.local/state/quickshell/user/generated/terminal/sequences.txt
    end

    set -g fish_color_command cyan --bold
    set -g fish_color_param normal
    set -g fish_color_quote green
    set -g fish_color_operator magenta
    set -g fish_color_error brred
    set -g fish_color_autosuggestion brblack --dim
    set -g fish_color_comment brblack --italics
    set -g fish_color_redirection blue --bold
    set -g fish_color_end magenta
    set -g fish_color_escape yellow
    set -g fish_color_selection --background=blue black
    set -g fish_pager_color_prefix cyan --bold
    set -g fish_pager_color_description brblack
    set -g fish_pager_color_selected_background --background=blue
    set -g fish_pager_color_selected_completion black --bold
    set -g fish_color_cwd cyan
    alias neofetch fastfetch
    if isatty stdout; and not set -q fish_private_mode
        if test "$LINES" -lt 13; or test "$COLUMNS" -lt 38
            fastfetch --logo none --structure title:os:shell
        else if test "$COLUMNS" -lt 64; or not set -q KITTY_WINDOW_ID
            fastfetch --logo none
        else
            fastfetch
        end
    end

    # Aliases
    # kitty doesn't clear properly so we need to do this weird printing
    alias clear "printf '\033[2J\033[3J\033[1;1H'"
    alias celar "printf '\033[2J\033[3J\033[1;1H'"
    alias claer "printf '\033[2J\033[3J\033[1;1H'"
    alias pamcan pacman
    alias q 'qs -c jangir-Shell'
    if test "$TERM" != "linux"
        alias ls 'eza --icons=auto'
    end
    if test "$TERM" = "xterm-kitty"
        alias ssh 'kitten ssh'
    end
end



# Use Kitty's ANSI palette so fzf follows wallpaper changes.
if status is-interactive; and test "$TERM" = xterm-kitty; and type -q fzf
    set -gx FZF_DEFAULT_OPTS "--height=65% --layout=reverse --border=rounded --padding=0,1 --info=inline-right --highlight-line --prompt='  ' --pointer='❯' --marker='◆' --color=bg:-1,fg:-1,bg+:0,fg+:15,hl:6,hl+:14,prompt:2,pointer:2,marker:5,border:4,label:6,info:8,spinner:5,header:8,preview-border:8 --bind=ctrl-/:toggle-preview"
    set -gx FZF_CTRL_R_OPTS "--border-label='    History  '"
    set -gx FZF_CTRL_T_OPTS "--border-label='    Files  ' --preview='if test -d {}; eza -1 --icons=always --color=always -- {}; else; bat --color=always --style=numbers --line-range=:180 -- {}; end' --preview-window='right,50%,border-left,<90(down,45%,border-top)'"
    set -gx FZF_ALT_C_OPTS "--border-label='    Directories  ' --preview='eza -1 --icons=always --color=always -- {}' --preview-window='right,45%,border-left,<90(down,45%,border-top)'"
    fzf --fish | source
end
