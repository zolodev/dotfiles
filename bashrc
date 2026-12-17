#
# ~/.bashrc
#

[[ $- != *i* ]] && return

colors() {
	local fgc bgc vals seq0

	printf "Color escapes are %s\n" '\e[${value};...;${value}m'
	printf "Values 30..37 are \e[33mforeground colors\e[m\n"
	printf "Values 40..47 are \e[43mbackground colors\e[m\n"
	printf "Value  1 gives a  \e[1mbold-faced look\e[m\n\n"

	# foreground colors
	for fgc in {30..37}; do
		# background colors
		for bgc in {40..47}; do
			fgc=${fgc#37} # white
			bgc=${bgc#40} # black

			vals="${fgc:+$fgc;}${bgc}"
			vals=${vals%%;}

			seq0="${vals:+\e[${vals}m}"
			printf "  %-9s" "${seq0:-(default)}"
			printf " ${seq0}TEXT\e[m"
			printf " \e[${vals:+${vals+$vals;}}1mBOLD\e[m"
		done
		echo; echo
	done
}

[ -r /usr/share/bash-completion/bash_completion ] && . /usr/share/bash-completion/bash_completion

# Change the window title of X terminals
case ${TERM} in
	xterm*|rxvt*|Eterm*|aterm|kterm|gnome*|interix|konsole*)
		PROMPT_COMMAND='echo -ne "\033]0;${USER}@${HOSTNAME%%.*}:${PWD/#$HOME/\~}\007"'
		;;
	screen*)
		PROMPT_COMMAND='echo -ne "\033_${USER}@${HOSTNAME%%.*}:${PWD/#$HOME/\~}\033\\"'
		;;
esac

use_color=true

# Set colorful PS1 only on colorful terminals.
# dircolors --print-database uses its own built-in database
# instead of using /etc/DIR_COLORS.  Try to use the external file
# first to take advantage of user additions.  Use internal bash
# globbing instead of external grep binary.
safe_term=${TERM//[^[:alnum:]]/?}   # sanitize TERM
match_lhs=""
[[ -f ~/.dir_colors   ]] && match_lhs="${match_lhs}$(<~/.dir_colors)"
[[ -f /etc/DIR_COLORS ]] && match_lhs="${match_lhs}$(</etc/DIR_COLORS)"
[[ -z ${match_lhs}    ]] \
	&& type -P dircolors >/dev/null \
	&& match_lhs=$(dircolors --print-database)
[[ $'\n'${match_lhs} == *$'\n'"TERM "${safe_term}* ]] && use_color=true

if ${use_color} ; then
	# Enable colors for ls, etc.  Prefer ~/.dir_colors #64489
	if type -P dircolors >/dev/null ; then
		if [[ -f ~/.dir_colors ]] ; then
			eval $(dircolors -b ~/.dir_colors)
		elif [[ -f /etc/DIR_COLORS ]] ; then
			eval $(dircolors -b /etc/DIR_COLORS)
		fi
	fi

	if [[ ${EUID} == 0 ]] ; then
		PS1='\[\033[01;31m\][\h\[\033[01;36m\] \W\[\033[01;31m\]]\$\[\033[00m\] '
	else
		PS1='\[\033[01;32m\][\u@\h\[\033[01;37m\] \W\[\033[01;32m\]]\$\[\033[00m\] '
	fi

	alias ls='ls --color=auto -h --group-directories-first'
	alias grep='grep --colour=auto'
	alias egrep='egrep --colour=auto'
	alias fgrep='fgrep --colour=auto'
else
	if [[ ${EUID} == 0 ]] ; then
		# show root@ when we don't have colors
		PS1='\u@\h \W \$ '
	else
		PS1='\u@\h \w \$ '
	fi
fi

unset use_color safe_term match_lhs sh

xhost +local:root > /dev/null 2>&1

complete -cf sudo

# Bash won't get SIGWINCH if another process is in the foreground.
# Enable checkwinsize so that bash will check the terminal size when
# it regains control.  #65623
# http://cnswww.cns.cwru.edu/~chet/bash/FAQ (E11)
shopt -s checkwinsize
shopt -s expand_aliases

# Enable history appending instead of overwriting.  #139609
shopt -s histappend

#
# # ex - archive extractor
# # usage: ex <file>
ex ()
{
  if [ -f $1 ] ; then
    case $1 in
      *.tar.bz2)   tar xjf $1   ;;
      *.tar.gz)    tar xzf $1   ;;
      *.bz2)       bunzip2 $1   ;;
      *.rar)       unrar x $1   ;;
      *.gz)        gunzip $1    ;;
      *.tar)       tar xf $1    ;;
      *.tbz2)      tar xjf $1   ;;
      *.tgz)       tar xzf $1   ;;
      *.zip)       unzip $1     ;;
      *.Z)         uncompress $1;;
      *.7z)        7z x $1      ;;
      *)           echo "'$1' cannot be extracted via ex()" ;;
    esac
  else
    echo "'$1' is not a valid file"
  fi
}


# ---------------------------------
#
# Custom Autorun commands
#
# ---------------------------------

# Startup tmux default view
#if [[ -n $SSH_CONNECTION ]] ; then
#
#    session_name="main"
#
#    # Check if a tmux session exists with the given name
#    tmux has-session -t="$session_name" 2>/dev/null
#
#    # Create the session if it doesn't exist
#    if [[ $? -ne 0 ]]; then
#        # creating new session
#        $HOME/.start_tmux.sh
#        echo "Creating tmux session named 'main'"
#    fi
#    
#    tmux attach -t "$session_name"
#    
#fi

# Only start/attach when outside an existing tmux session

if [[ -n "$SSH_CONNECTION" && -z "$TMUX" ]]; then

    session_name="main"

    # Check if session exists
    if ! tmux has-session -t "$session_name" 2>/dev/null; then
        echo "Creating tmux session named '$session_name'"
    fi

    # Start script handles both creation and attachment
    "$HOME/.start_tmux.sh"

fi



llog() {
    local logfile
    logfile=$(ls -t -- *.log 2>/dev/null | head -1)

    if [[ -z "$logfile" ]]; then
        echo "No log files found in current directory."
        return 1
    fi

    tail -f -- "$logfile"
}

# ---------------------------------
#
# Custom Aliases
#
# ---------------------------------

source /etc/os-release

alias cp="cp -i"                          # confirm before overwriting something
alias df='df -h'                          # human-readable sizes
alias free='free -m'                      # show sizes in MB
alias ll="ls -latr -h"
#alias llog="tail -f $(ls -t *.log | head -1)"
alias myr="cat /dev/urandom | tr -dc 'a-zA-Z0-9!#$%&()*+,-./:<=>?@[\]^_{}~' | fold -w 50 | head -n 20"
alias np='nano -w PKGBUILD'
alias grep="rg"
#alias vim="toolbox run vim"
#alias cat="bat"
alias cat='command -v bat >/dev/null 2>&1 && bat || batcat'
alias more=less
alias mux='~/.start_tmux.sh'
alias ta="tmux a"
#alias bake="time make -j $(nproc+1) V=s"
alias bake='time make -j $(( $(nproc) + 1 )) V=s'
alias top="htop "
#alias mk="make -j $(nproc+1)"
alias mk='make -j $(( $(nproc) + 1 ))'
alias python="python3"
alias py="python"
alias baked="time make -j1 V=sc"

#alias make="time make"
#alias bat="batcat"
# alias tmux="tmux source $HOME/.tmux.conf"
# alias ls='ls --color=auto -h --group-directories-first'

# Codium alias
#alias c="codium $1"
alias code="codium $1"
alias codium="flatpak run com.vscodium.codium"

if [[ "$ID" == "fedora" && "$VARIANT_ID" == "silverblue" ]]; then

    # Kör kommandon via toolbox automatiskt om de inte finns lokalt
    command_not_found_handle() {
        toolbox run "$@"
    }

fi

# ---------------------------------
#
# Custom Exports
#
# ---------------------------------

# Default Language
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8


# Default Editor
export EDITOR=/bin/vim

# better yaourt colors
# export YAOURT_COLORS="nb=1:pkg=1:ver=1;32:lver=1;45:installed=1;42:grp=1;34:od=1;41;5:votes=1;44:dsc=0:other=1;35"
#export VISUAL=vim
#export EDITOR="$VISUAL"

# bun
if [ -d "$HOME/.bun" ]; then
    export BUN_INSTALL="$HOME/.bun"
    export PATH=$BUN_INSTALL/bin:$PATH
fi

# export QT_SELECT=4

# Ensure to add ssh-key
#eval "$(ssh-agent -s)" > /dev/null
#ssh-add ~/.ssh/id_*_ed25519


# ---------------------------------
# SSH Agent
# ---------------------------------

# Do not start a local agent when using SSH agent forwarding
if [[ -z "$SSH_CONNECTION" ]] || [[ -z "$SSH_AUTH_SOCK" ]]; then

    if [[ -z "$SSH_AUTH_SOCK" ]] || ! ssh-add -l >/dev/null 2>&1; then
        eval "$(ssh-agent -s)" >/dev/null
    fi

    # Add existing SSH keys
    for key in "$HOME"/.ssh/id_*_ed25519; do
        [[ -f "$key" ]] || continue
        ssh-add "$key" 2>/dev/null
    done

fi
