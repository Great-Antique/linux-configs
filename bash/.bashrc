# If not running interactively, don't do anything
[ -z "$PS1" ] && return

include(){

    baseDir=$(dirname ${BASH_SOURCE[0]})'/'
    configsDir=$baseDir'configs/'
    declare -a configsArray
    isRequired=0

    for arg in "$@" 
    do
        case $arg in
            -s)
                configsDir=$baseDir'.configs/'
                ;;
            -t)
                configsDir=$baseDir'themes/'
                ;;
            -r)
                isRequired=1
                ;;
            *)
                configsArray=("${configsArray[@]}" "$arg")
                ;;
        esac
    done

    for configName in "${configsArray[@]}"
    do
        config=$configsDir$configName".bash"

        if [[ -f $config ]]; then
            source $config
        else
            if [[ $isRequired == 1 ]]
            then
                echo "Required config $config doesn't exists"
                return 1;
            # else
            #     echo "Config $config doesn't exists"
            fi
        fi
    done
    
    unset config    
    unset configName
    unset configsArray
    unset isRequired
    unset configsDir

}

if [[ -z $include ]]
then
    include main git grep mysql svn locale z
else
    include $include
fi

if [[ -z $sinclude ]]
then
    include -s work
else
    include -s $sinclude
fi

if [[ -z $theme ]]
then
    include -t main
else
    include -t $theme
fi

### Attach screens on remote server

if [ -n "$SSH_CLIENT" ] || [ -n "$SSH_TTY" ]; then
    if [ -n $STY ]; then
        if  [ `screen -ls | grep 'Detached' | wc -l` -eq 1 ]; then
            screen -rd
        fi
    fi
fi


# set PATH so it includes user's private bin if it exists
if [ -d "$HOME/bin" ] ; then
    PATH="$HOME/bin:$PATH"
fi
# set PATH so it includes linux-configs bin if it exists
baseDir=$(dirname ${BASH_SOURCE[0]})'/'
binDir=$baseDir'bin'
if [ -d $binDir ] ; then
    PATH="$binDir:$PATH"
fi
# add composer bin to PATH
if [ -d "$HOME/.composer/vendor/bin" ] ; then
    PATH="$HOME/.composer/vendor/bin:$PATH"
fi
# add composer alter bin to PATH
if [ -d "$HOME/.config/composer/vendor/bin" ] ; then
    PATH="$HOME/.config/composer/vendor/bin:$PATH"
fi

# Symfony autocomplete
type symfony-autocomplete >> /dev/null 2>&1
if [ $? -eq 0 ]; then
    eval "$(symfony-autocomplete --aliases spress --aliases robo --aliases phpunit --aliases symfony --aliases behat --aliases composer1 --aliases composer2 --aliases console-tool)"
fi

# --------------------------------------------------
# GNU Screen launcher
# --------------------------------------------------
screen() {
    SCREEN_BASE_DIR="$PWD" command screen "$@"
}

# --------------------------------------------------
# GNU Screen: dynamic window titles
# Compatible with Bash 3.2
# --------------------------------------------------

if [[ -n "$STY" && -z "$__SCREEN_TITLE_SETUP" ]]; then
    __SCREEN_TITLE_SETUP=1

    # Fallback for sessions started without our wrapper.
    if [[ -z "$SCREEN_BASE_DIR" ]]; then
        SCREEN_BASE_DIR="$PWD"
        export SCREEN_BASE_DIR
    fi

    # Set GNU Screen window title.
    __screen_set_title() {
        printf '\033k%s\033\\' "$1"
    }

    # Show path relative to the original Screen directory.
    __screen_title_precmd() {
        local base="${SCREEN_BASE_DIR%/}"
        local current="$PWD"
        local title

        [[ -z "$base" ]] && base="/"

        if [[ "$current" == "$base" ]]; then
            title="."
        elif [[ "$base" == "/" ]]; then
            title="${current#/}"
        elif [[ "$current" == "$base/"* ]]; then
            title="${current#"$base"/}"
        elif [[ "$current" == "$HOME" ]]; then
            title="~"
        elif [[ "$current" == "$HOME/"* ]]; then
            title="~/${current#"$HOME"/}"
        else
            title="$current"
        fi

        __screen_set_title "$title"
    }

    # Display the foreground command.
    __screen_title_preexec() {
        local cmd="$1"

        # Ignore shell/prompt bookkeeping.
        case "$cmd" in
            __screen_title_*|_z*|'history -a')
                return
                ;;
        esac

        # Normalize whitespace.
        cmd="${cmd//$'\n'/ }"
        cmd="${cmd//$'\r'/ }"

        # Limit title length.
        cmd="${cmd:0:60}"

        [[ -n "$cmd" ]] && __screen_set_title "$cmd"
    }

    # Detect commands before execution.
    trap '__screen_title_preexec "$BASH_COMMAND"' DEBUG

    # Keep the existing PROMPT_COMMAND and append the title update (shows the
    # directory again once a command finishes).
	case "${PROMPT_COMMAND:-}" in
		*__screen_title_precmd*)
			;;
		*)
			PROMPT_COMMAND="${PROMPT_COMMAND}
	__screen_title_precmd"
			;;
	esac
fi

