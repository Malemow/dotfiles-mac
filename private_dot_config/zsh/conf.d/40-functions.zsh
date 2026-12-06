# rg + fzf 互動式全文搜尋
rgi() {
  local out file line
  out=$(rg --line-number --column --color=always "${@:-}" |
    fzf --ansi --delimiter=: \
        --preview 'bat --style=numbers --color=always --highlight-line {2} {1}' \
        --preview-window 'right:60%:+{2}-/2') || return
  file=${out%%:*}; line=$(cut -d: -f2 <<<"$out")
  [[ -n $file ]] && nvim "+$line" "$file"
}

# tmux: 只有當整個 session 剩最後一個 window/pane 時，exit 才改為 detach
if [[ -n $TMUX ]]; then
  exit() {
    local win_count=$(tmux display-message -p '#{session_windows}')
    local pane_count=$(tmux display-message -p '#{window_panes}')
    if [[ "$win_count" -eq 1 && "$pane_count" -eq 1 ]]; then
      tmux detach
    else
      builtin exit "$@"
    fi
  }
fi
