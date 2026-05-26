# -*- mode: sh; -*-
# vim: set ft=sh :
# onlyteo Theme v1.2.5
#
# Heavily based on the Dracula theme by Zeno Rocha <hi@zenorocha.com> and Avalon Williams <avalonwilliams@protonmail.com>.
#
# @author Teo <onlyteo@onlyteo.com>

# Initialization {{{
source ${0:A:h}/lib/async.zsh
autoload -Uz add-zsh-hook
setopt PROMPT_SUBST
typeset -g -A kubectx_mapping
async_init
PROMPT=''
# }}}

# Options {{{
# Set to 0 to disable the git status
ONLYTEO_DISPLAY_GIT=${ONLYTEO_DISPLAY_GIT:-1}

# Set to 1 to show the date
ONLYTEO_DISPLAY_TIME=${ONLYTEO_DISPLAY_TIME:-0}

# Set to 1 to show the 'context' segment
ONLYTEO_DISPLAY_CONTEXT=${ONLYTEO_DISPLAY_CONTEXT:-0}

# Changes the arrow icon
ONLYTEO_ARROW_ICON=${ONLYTEO_ARROW_ICON:-➜ }

# Set to 1 to use a new line for commands
ONLYTEO_DISPLAY_NEW_LINE=${ONLYTEO_DISPLAY_NEW_LINE:-0}

# Set to 1 to show full path of current working directory
ONLYTEO_DISPLAY_FULL_CWD=${ONLYTEO_DISPLAY_FULL_CWD:-0}

# function to detect if git has support for --no-optional-locks
onlyteo_test_git_optional_lock() {
	local git_version=${DEBUG_OVERRIDE_V:-"$(git version | cut -d' ' -f3)"}
	local git_version="$(git version | cut -d' ' -f3)"
	# test for git versions < 2.14.0
	case "$git_version" in
		[0-1].*)
			echo 0
			return 1
			;;
		2.[0-9].*)
			echo 0
			return 1
			;;
		2.1[0-3].*)
			echo 0
			return 1
			;;
	esac

	# if version > 2.14.0 return true
	echo 1
}

# use --no-optional-locks flag on git
ONLYTEO_GIT_NOLOCK=${ONLYTEO_GIT_NOLOCK:-$(onlyteo_test_git_optional_lock)}

# time format string
if [[ -z "$ONLYTEO_TIME_FORMAT" ]]; then
	ONLYTEO_TIME_FORMAT="%-H:%M"
	# check if locale uses AM and PM
	if locale -ck LC_TIME 2>/dev/null | grep -q '^t_fmt="%r"$'; then
		ONLYTEO_TIME_FORMAT="%-I:%M%p"
	fi
fi
# }}}

# Status segment {{{
onlyteo_arrow() {
	if [[ "$1" = "start" ]] && (( ! ONLYTEO_DISPLAY_NEW_LINE )); then
		print -P "$ONLYTEO_ARROW_ICON"
	elif [[ "$1" = "end" ]] && (( ONLYTEO_DISPLAY_NEW_LINE )); then
		print -P "\n$ONLYTEO_ARROW_ICON"
	fi
}

# arrow is green if last command was successful, red if not, 
# turns yellow in vi command mode
PROMPT+='%(1V:%F{yellow}:%(?:%F{green}:%F{red}))%B$(onlyteo_arrow start)'
# }}}

# Time segment {{{
onlyteo_time_segment() {
	if (( ONLYTEO_DISPLAY_TIME )); then
		print -P "%D{$ONLYTEO_TIME_FORMAT} "
	fi
}

PROMPT+='%F{green}%B$(onlyteo_time_segment)'
# }}}

# User context segment {{{
onlyteo_context() {
	if (( ONLYTEO_DISPLAY_CONTEXT )); then
		if [[ -n "${SSH_CONNECTION-}${SSH_CLIENT-}${SSH_TTY-}" ]] || (( EUID == 0 )); then
			echo '%n@%m '
		else
			if (( $+commands[kubectl] )); then
				local current_context=$(kubectl config current-context 2> /dev/null)
				if [[ -n "$current_context" ]]; then
					echo "%n@${kubectx_mapping[$current_context]:-${current_context:gs/%/%%}}"
				else
					echo '%n@%F{green}localhost '
				fi
			else
				echo '%n@%F{green}localhost '
			fi
		fi
	fi
}

PROMPT+='%F{magenta}%B$(onlyteo_context)'
# }}}

# Directory segment {{{
onlyteo_directory() {
	if (( ONLYTEO_DISPLAY_FULL_CWD )); then
		print -P '%~ '
	else
		print -P '%c '
	fi
}

PROMPT+='%F{blue}%B$(onlyteo_directory)'
# }}}

# Custom variable {{{
custom_variable_prompt() {
	[[ -z "$ONLYTEO_CUSTOM_VARIABLE" ]] && return
	echo "%F{yellow}$ONLYTEO_CUSTOM_VARIABLE "
}

PROMPT+='$(custom_variable_prompt)'
# }}}

# Async git segment {{{

onlyteo_git_status() {
	(( ! ONLYTEO_DISPLAY_GIT )) && return
	cd "$1"
	
	local ref branch lockflag
	
	(( ONLYTEO_GIT_NOLOCK )) && lockflag="--no-optional-locks"

	ref=$(=git $lockflag symbolic-ref --quiet HEAD 2>/dev/null)

	case $? in
		0)   ;;
		128) return ;;
		*)   ref=$(=git $lockflag rev-parse --short HEAD 2>/dev/null) || return ;;
	esac

	branch=${ref#refs/heads/}
	
	if [[ -n $branch ]]; then
		echo -n "${ZSH_THEME_GIT_PROMPT_PREFIX}${branch}"

		local git_status icon
		git_status="$(LC_ALL=C =git $lockflag status 2>&1)"
		
		if [[ "$git_status" =~ 'new file:|deleted:|modified:|renamed:|Untracked files:' ]]; then
			echo -n "$ZSH_THEME_GIT_PROMPT_DIRTY"
		else
			echo -n "$ZSH_THEME_GIT_PROMPT_CLEAN"
		fi

		echo -n "$ZSH_THEME_GIT_PROMPT_SUFFIX"
	fi
}

onlyteo_git_callback() {
	ONLYTEO_GIT_STATUS="$3"
	zle && zle reset-prompt
	async_stop_worker onlyteo_git_worker onlyteo_git_status "$(pwd)"
}

onlyteo_git_async() {
	async_start_worker onlyteo_git_worker -n
	async_register_callback onlyteo_git_worker onlyteo_git_callback
	async_job onlyteo_git_worker onlyteo_git_status "$(pwd)"
}

add-zsh-hook precmd onlyteo_git_async

PROMPT+='$ONLYTEO_GIT_STATUS'

ZSH_THEME_GIT_PROMPT_CLEAN=") %F{green}%B✔ "
ZSH_THEME_GIT_PROMPT_DIRTY=") %F{yellow}%B✗ "
ZSH_THEME_GIT_PROMPT_PREFIX="%F{cyan}%B("
ZSH_THEME_GIT_PROMPT_SUFFIX="%f%b"
# }}}

# Linebreak {{{
PROMPT+='%(1V:%F{yellow}:%(?:%F{green}:%F{red}))%B$(onlyteo_arrow end)'
# }}}

# define widget without clobbering old definitions
onlyteo_defwidget() {
	local fname=dracula-wrap-$1
	local prev=($(zle -l -L "$1"))
	local oldfn=${prev[4]:-$1}

	# if no existing zle functions, just define it normally
	if [[ -z "$prev" ]]; then
		zle -N $1 $2
		return
	fi

	# if already defined, return
	[[ "${prev[4]}" = $fname ]] && return
	
	oldfn=${prev[4]:-$1}

	zle -N dracula-old-$oldfn $oldfn

	eval "$fname() { $2 \"\$@\"; zle dracula-old-$oldfn -- \"\$@\"; }"

	zle -N $1 $fname
}

# ensure vi mode is handled by prompt
onlyteo_zle_update() {
	if [[ $KEYMAP = vicmd ]]; then
		psvar[1]=vicmd
	else
		psvar[1]=''
	fi

	zle reset-prompt
	zle -R
}

onlyteo_defwidget zle-line-init onlyteo_zle_update
onlyteo_defwidget zle-keymap-select onlyteo_zle_update

# Ensure effects are reset
PROMPT+='%f%b'
