status is-interactive; or return

type -q fnm; and fnm env --use-on-cd --shell fish | source
type -q zoxide; and zoxide init fish --cmd cd | source
type -q fzf; and fzf --fish | source

set -gx FZF_DEFAULT_COMMAND 'fd --type f --strip-cwd-prefix --hidden --exclude .git'
set -gx FZF_DEFAULT_OPTS '--layout=reverse --height=80% --border --info=inline'
set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
set -gx FZF_CTRL_T_OPTS "--preview 'bat -n --color=always {}'"
set -gx FZF_ALT_C_COMMAND 'fd --type d --strip-cwd-prefix --hidden --exclude .git'
set -gx FZF_ALT_C_OPTS "--preview 'eza --tree --icons --level=2 --color=always {}'"
set -gx FZF_CTRL_R_OPTS '--preview-window hidden'
