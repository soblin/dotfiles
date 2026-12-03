# ~/.zshrc: executed by zsh for interactive shells (macOS)

HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt hist_ignore_dups share_history

bindkey -e

# completion, including the commands installed by Homebrew
if [ -n "$HOMEBREW_PREFIX" ]; then
    fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
fi
autoload -Uz compinit && compinit

# colors of BSD ls
export CLICOLOR=1

# the aliases and rc files are shared with bash on Linux
if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

for file in ~/.config/rcs/*.rc(N); do
    source "$file"
done
