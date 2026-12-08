status is-interactive; or return

type -q fnm; and fnm env --use-on-cd --shell fish | source
type -q zoxide; and zoxide init fish --cmd cd | source

set -gx FZF_DEFAULT_COMMAND 'fd --type f --strip-cwd-prefix --hidden --exclude .git'
set -gx FZF_DEFAULT_OPTS '--layout=reverse --height=80% --border --info=inline'
