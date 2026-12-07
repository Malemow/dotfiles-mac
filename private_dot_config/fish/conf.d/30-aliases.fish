status is-interactive; or return

alias ls "eza --icons --group-directories-first"
alias ll "eza -l --icons --git --group-directories-first --header --time-style=long-iso"
alias la "eza -la --icons --git --group-directories-first --header --time-style=long-iso"
alias lt "eza --tree --icons --group-directories-first --level=2"
alias lg "eza -la --icons --git --group-directories-first --header --time-style=long-iso --git-ignore"
alias cat bat
alias du dust
alias df duf
alias top btop
alias htop btop
alias vi nvim
alias vim nvim
alias diff delta
alias rgf "rg --files"
alias rgh "rg --no-ignore"

# 取代 OMZ git plugin 的常用縮寫
abbr -a gst 'git status'
abbr -a gco 'git checkout'
abbr -a gaa 'git add --all'
abbr -a gcm 'git commit -m'
abbr -a gp  'git push'
abbr -a gl  'git pull'
abbr -a gd  'git diff'
