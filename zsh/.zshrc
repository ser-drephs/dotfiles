# custom rc for sourcing in bashrc or zshrc
# $SCRIPT_ROOT > "./system/scripts"
# $CONFIG_ROOT > "./system/config"

export VISUAL=
export EDITOR=$VISUAL

ZSH_CUSTOM=$CONFIG_ROOT/zsh-custom

# terminal
alias cd..="cd .."

# lazy apps
export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"
alias lg="lazygit"
alias ld="lazydocker"

# alias vs=". $SCRIPT_ROOT/invoke_solution.sh"
alias vs=". $SCRIPT_ROOT/invoke.sh"
alias vsn="$SCRIPT_ROOT/invoke.sh"

source $SCRIPT_ROOT/reminder.sh

alias tslg="$SCRIPT_ROOT/split-lazy-git.sh"
alias t="task"
alias tg="task -g"

[[ "$TERM_PROGRAM" == "vscode" || "$TERM_PROGRAM" == "integrated" ]] && source "$CONFIG_ROOT/zshrc-integrated"

autoload -U compinit
compinit -i
