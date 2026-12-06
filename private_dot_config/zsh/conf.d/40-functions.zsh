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

# Claude Code 專案層級 Skills 互動式掛載 / 卸載
skill-on() {
  mkdir -p .claude/skills
  grep -qxF '.claude/skills/' .git/info/exclude 2>/dev/null || echo '.claude/skills/' >> .git/info/exclude 2>/dev/null
  local selected
  selected=$(command ls "$HOME/.agents/skills" | fzf -m --prompt="啟用專案 Skills (Tab多選 / Enter確認): ")
  for s in ${(f)selected}; do
    ln -sfn "$HOME/.agents/skills/$s" ".claude/skills/$s"
    echo "✔ 已掛載: $s"
  done
}

skill-off() {
  [[ ! -d .claude/skills ]] && return
  local selected
  selected=$(command ls .claude/skills | fzf -m --prompt="卸載專案 Skills (Tab多選 / Enter確認): ")
  for s in ${(f)selected}; do
    rm -f ".claude/skills/$s"
    echo "✔ 已卸載: $s"
  done
}
