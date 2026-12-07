/opt/homebrew/bin/brew shellenv fish | source
fish_add_path ~/.local/bin ~/.cargo/bin

set -gx PNPM_HOME $HOME/Library/pnpm
fish_add_path $PNPM_HOME/bin
set -gx RIPGREP_CONFIG_PATH $HOME/.config/ripgrep/ripgreprc
