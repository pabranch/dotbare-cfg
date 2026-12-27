# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples
#
# shellcheck shell=bash
# shellcheck disable=SC1090

# Use XDG config location for Pi
PI_CODING_AGENT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/pi"
export PI_CODING_AGENT_DIR

# Use XDG config location for Claude Code
CLAUDE_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/claude"
export CLAUDE_CONFIG_DIR

# Readline configuration lives under XDG config directories
INPUTRC="$HOME/.config/readline/inputrc"
export INPUTRC

# If not running interactively, don't do anything
case $- in
*i*) ;;
*) return ;;
esac

# load our runtime utilities; eg detect_platform etc.
[ -e "$HOME/.local/lib/runtime.sh" ] && source "$HOME/.local/lib/runtime.sh"

# Shared Bash helpers.
# shellcheck disable=SC1091
[ -f "$HOME/.config/bash/functions.sh" ] && source "$HOME/.config/bash/functions.sh"

platform=$(detect_platform)

# run any platform specific initialization
[ -e "$HOME/.local/lib/init-$platform.sh" ] && source "$HOME/.local/lib/init-$platform.sh"

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
	debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
xterm-color | *-256color) color_prompt=yes ;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
	if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
		# We have color support; assume it's compliant with Ecma-48
		# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
		# a case would tend to support setf rather than setaf.)
		color_prompt=yes
	else
		color_prompt=
	fi
fi

if [ "$color_prompt" = yes ]; then
	PS1='${debian_chroot:+($debian_chroot)}\[\e[32;2m\]\u\[\e[0;32;1m\]@\[\e[32m\]\h\[\e[0m\]:\[\e[34;1m\]\w\n\[\e[0;96m\]\$\[\e[0m\] '
	export PROMPT_DIRTRIM=2
else
	PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm* | rxvt*)
	PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
	;;
*) ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
	test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
	alias ls='ls --color=auto'
	alias dir='dir --color=auto'
	alias vdir='vdir --color=auto'

	alias grep='grep --color=auto'
	alias fgrep='fgrep --color=auto'
	alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -l'
alias la='ls -A'
alias l='ls -CF'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
	. ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
	if [ -f /usr/share/bash-completion/bash_completion ]; then
		# shellcheck disable=SC1091
		. /usr/share/bash-completion/bash_completion
	elif [ -f /etc/bash_completion ]; then
		# shellcheck disable=SC1091
		. /etc/bash_completion
	fi
fi

# explicitly load git completion since it is lazy loaded normally
if [ -f /usr/share/bash-completion/completions/git ]; then
	. /usr/share/bash-completion/completions/git
elif [ -f /etc/bash-completion.d/git ]; then
	. /etc/bash-completion.d/git
fi

### Customizations ###

# vim all the things
set -o vi
export EDITOR=vim
export VISUAL=vim

# bare git repo for dotfile management and fuzzy command args
if [ -f ~/.dotbare/dotbare.plugin.bash ]; then
	source ~/.dotbare/dotbare.plugin.bash
	alias dotbare="~/.dotbare/dotbare"
	alias cfg=dotbare
	alias gfz='dotbare --git'
else
	alias cfg='git --git-dir=$HOME/.cfg/ --work-tree=$HOME'
fi

# cuz lazy/typos
g() {
	local arg subcommand='' skip_option_value=''
	# Find the Git subcommand, skipping global options and their values.
	for arg in "$@"; do
		if [[ -n $skip_option_value ]]; then
			skip_option_value=
			continue
		fi
		case $arg in
		-c | --config-env | --git-dir | --work-tree | --namespace) skip_option_value=1 ;;
		-*) ;;
		*)
			subcommand=$arg
			break
			;;
		esac
	done

	if ([[ $* != *"-C"* && $subcommand != clone ]] &&
		! git rev-parse --git-dir &>/dev/null &&
		_is_command cfg); then
		[[ $PWD != "$HOME" ]] && echo "  -- not git repo; using cfg instead --" >&2
		cfg "$@"
	else
		git "$@"
	fi
}

# enable git completion for g and cfg
if type __git_complete &>/dev/null; then
	__git_complete g __git_main
	__git_complete cfg __git_main
fi

# quit-if-one-screen,ignore-case,RAW ctrl chars,quit-at-eof,no-init
# https://explainshell.com/explain?cmd=less+-FiReX
export LESS=-FiReX

# initialize brew if available
# https://docs.brew.sh/Tips-and-Tricks#load-homebrew-from-the-same-dotfiles-on-different-operating-systems
_is_command brew || export \
	PATH="/opt/homebrew/bin:/home/linuxbrew/.linuxbrew/bin:/usr/local/bin:$PATH"
_is_command brew && eval "$(brew shellenv)"
if [[ -n $HOMEBREW_PREFIX ]]; then
	# https://docs.brew.sh/Shell-Completion#configuring-completion-in-bash
	if [[ -r "${HOMEBREW_PREFIX}/etc/profile.d/bash_completion.sh" ]]; then
		unset BASH_COMPLETION_VERSINFO # ensures the HB completions are used
		source "${HOMEBREW_PREFIX}/etc/profile.d/bash_completion.sh"
	else
		for COMPLETION in "${HOMEBREW_PREFIX}/etc/bash_completion.d/"*; do
			[[ -r "${COMPLETION}" ]] && source "${COMPLETION}"
		done
	fi
	# only update once every 24 hours
	export HOMEBREW_AUTO_UPDATE_SECS=86400
	# Keep Homebrew's vendored Ruby (it bundles Fiddle, needed for the Landlock
	# sandbox). Without this, `brew cleanup` deletes it because the Cellar ruby on
	# PATH counts as a valid system ruby.
	# See https://github.com/Homebrew/brew/issues/24509
	export HOMEBREW_FORCE_VENDOR_RUBY=1
fi

# Create `outdated` alias for any package managers
# shellcheck disable=SC2119
_outdated

# Set up fzf key bindings and fuzzy completion
_is_command fzf && eval "$(fzf --bash)"

# prompt config - must come before zoxide
if _is_command starship; then
	eval -- "$(starship init bash --print-full-init)"
fi

if _is_command bat; then
	alias cat='bat -p'
fi

if _is_command fastfetch; then
	alias about='clear;echo;fastfetch;echo'
fi

if _is_command yazi; then
	alias yz='yazi'
fi

# Prefer self-managed mise, including when .profile has not run yet.
if [[ -x "$HOME/.local/bin/mise" ]]; then
	export PATH="$HOME/.local/bin:$PATH"
fi

# git-bash chokes on paths with mise activate
if [[ $platform != "msys" ]] && _is_command mise; then
	eval "$(mise activate bash)"
fi

if _is_command tmux; then
	tma() {
		session=${1:-main}
		tmux new -A -s "$session"
	}
fi

if _is_command docker; then
	alias dkr=docker
fi

if _is_command podman; then
	alias pdm=podman
	if ! _is_command docker; then
		alias docker=podman
		alias dkr=podman
	fi
fi

alias ls='ls -Fh --ignore={NTUSER.DAT,ntuser.dat}*'

if _is_command wslpath; then
	_source_if_exists "$HOME/.local/lib/wsl.sh"
fi

if _is_command eza; then
	alias ls='eza'
	alias tree='eza -T'
fi

if _is_command atuin; then
	# fzf and Atuin both want Ctrl-R; keep Atuin's, disable fzf's
	bind -r '\C-r'
	eval "$(atuin init bash)"
fi

# cd w/ memory
if _is_command zoxide; then
	eval "$(zoxide init bash)"
	alias cd=z
	alias cdi=zi
fi

#  run last to override any previous aliases, variables, etc
_source_if_exists "$HOME/.bashrc.local"

# vvvvv to be organized vvvvv

alias lal='ls -Al'
alias lla='lal' # duplicated for muscle memory/typo tolerance
alias md='mkdir'
alias rd='rmdir'
alias cls='clear'
alias shell='exec $SHELL'
alias v='vim'
alias c='cat'
alias sudop='sudo env PATH=$PATH'
alias guplgst='g upp;g lga -10;g st'
alias cfguplgst='cfg upp;g lga -10;g st'
alias ..='cd ..'
alias ...='cd ../..'
alias fk='sudo $(fc -lnr -1)'
alias plz='sudo $(fc -lnr -1)' # depending on mood ;-)

# Shared libraries for the mise-selected CUDA build of llama.cpp
export LD_LIBRARY_PATH="$HOME/.local/opt/llama.cpp-cuda/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

# Store and discover llama.cpp models under XDG data
export LLAMA_ARG_MODELS_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/llama.cpp/models"
