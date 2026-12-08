# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Colors
unset LSCOLORS
export CLICOLOR=1
export CLICOLOR_FORCE=1

# Don't require escaping globbing characters in zsh.
unsetopt nomatch

# https://unix.stackexchange.com/questions/167582/why-zsh-ends-a-line-with-a-highlighted-percent-symbol
unsetopt prompt_cr
unsetopt prompt_sp

# Include alias file (if present) containing aliases for ssh, etc.
if [ -f $HOME/.aliases ]
then
  source $HOME/.aliases
fi

# Load Antigen
# source "$HOME/antigen.zsh"
#
# if type brew &>/dev/null
# then
#   FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}"
#
#   autoload -Uz compinit
#   compinit
# fi
#
# # Load Antigen configurations
# antigen init ~/.antigenrc

# Antidote static plugin loading
zsh_plugins="${ZDOTDIR:-$HOME}/.zsh_plugins"

# Full path, not `brew --prefix`: brew is only on PATH in login shells (.zprofile)
if [[ -d /opt/homebrew/opt/antidote ]]; then
  fpath=("/opt/homebrew/opt/antidote/share/antidote/functions" $fpath)
else
  fpath=("${ZDOTDIR:-$HOME}/.antidote/functions" $fpath)
fi

autoload -Uz antidote

# Rebuild when the plugin list changed, or when an earlier failed run left an empty file
if [[ ! -s "${zsh_plugins}.zsh" || ! "${zsh_plugins}.zsh" -nt "${zsh_plugins}.txt" ]]; then
  antidote bundle < "${zsh_plugins}.txt" >| "${zsh_plugins}.zsh"
fi

source "${zsh_plugins}.zsh"

# Homebrew completions
if type brew &>/dev/null; then
  FPATH="$(brew --prefix)/share/zsh/site-functions:${FPATH}"
fi

# Initialize completions
autoload -Uz compinit
compinit

# Navigation: zoxide (z, zi) and fzf (Ctrl-R, Ctrl-T, Alt-C)
eval "$(zoxide init zsh)"
export FZF_DEFAULT_OPTS='--height=~9'  # 7 results + info + prompt
source <(fzf --zsh)

# History
HISTSIZE=20000 # Lines of history to keep in memory for current session
HISTFILESIZE=20000 # Number of commands to save in the file
SAVEHIST=20000 # Number of history entries to save to disk
HISTFILE=~/.zsh_history # Where to save history to disk
HISTDUP=erase # Erase duplicates in the history file
setopt hist_ignore_dups # Ignore duplicates
setopt hist_ignore_all_dups
setopt hist_reduce_blanks
setopt pushd_silent

# Tell homebrew to not autoupdate every single time I run it (just once a week).
export HOMEBREW_AUTO_UPDATE_SECS=604800

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

export GPG_TTY=$TTY   # not $(tty): p10k instant prompt redirects stdin, so tty prints "not a tty"
export TICKETS_DIR="$HOME/.tickets"

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end
eval "$(mise activate zsh)"

export DO_NOT_TRACK=1
