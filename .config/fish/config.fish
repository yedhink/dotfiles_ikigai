# Don't display any greeting messages
set -gx fish_greeting ''

# Initialize mise first so it can override system tools
mise activate fish | source

# modular configs
source $HOME/.config/fish/functions/env.fish
source $HOME/.config/fish/functions/aliases.fish
source $HOME/.config/fish/functions/functions.fish
source $HOME/.config/fish/functions/fzf.fish

zoxide init fish | source
fzf --fish | source
starship init fish | source
