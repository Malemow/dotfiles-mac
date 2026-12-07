function rgi
    set -l out (rg --line-number --column --color=always $argv | \
        fzf --ansi --delimiter=: \
            --preview 'bat --style=numbers --color=always --highlight-line {2} {1}' \
            --preview-window 'right:60%:+{2}-/2'); or return
    set -l parts (string split : -- $out)
    test -n "$parts[1]"; and nvim +$parts[2] $parts[1]
end

if set -q TMUX
    function exit
        if test (tmux display-message -p '#{session_windows}') -eq 1 \
            -a (tmux display-message -p '#{window_panes}') -eq 1
            tmux detach
        else
            builtin exit $argv
        end
    end
end
