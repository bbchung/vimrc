# shellcheck shell=bash
[[ $- == *i* ]] || return 0

HISTCONTROL=ignoreboth
HISTSIZE=1000
HISTFILESIZE=2000
shopt -s histappend checkwinsize

[[ -x /usr/bin/lesspipe ]] && eval "$(SHELL=/bin/sh lesspipe)"

# Prompt and terminal title
if [[ -z ${debian_chroot-} && -r /etc/debian_chroot ]]; then
    debian_chroot=$(</etc/debian_chroot)
fi

case $TERM in
    xterm-color | *-256color) color_prompt=yes ;;
esac
if [[ -n $force_color_prompt ]]; then
    if [[ -x /usr/bin/tput ]] && tput setaf 1 &>/dev/null; then
        color_prompt=yes
    else
        color_prompt=
    fi
fi

if [[ $color_prompt == yes ]]; then
    PS1="${debian_chroot:+($debian_chroot)}\[\033[38;5;94m\]\t>\[\033[00m\] \[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\[\033[03;31m\]\$(__git_ps1 \ %s)\[\033[00m\]\$ "
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

case $TERM in
    xterm* | rxvt*)
        PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
        ;;
esac

if [[ -x /usr/bin/dircolors ]]; then
    if [[ -r ~/.dircolors ]]; then
        eval "$(dircolors -b ~/.dircolors)"
    else
        eval "$(dircolors -b)"
    fi
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Example usage
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

[[ -f $HOME/.bash_aliases ]] && . "$HOME/.bash_aliases"

# Load completions before switching grep to rg and ls to lsd.
if ! shopt -oq posix; then
    if [[ -f /usr/share/bash-completion/bash_completion ]]; then
        . /usr/share/bash-completion/bash_completion
    elif [[ -f /etc/bash_completion ]]; then
        . /etc/bash_completion
    fi
fi

. "$HOME/.cargo/env"

alias python3='/usr/bin/python3.13'
alias gg='cd $(git rev-parse --show-toplevel)'
alias grep='rg'
alias e='exit'
alias v=nvim
alias vi=nvim
alias n=nvim
alias g='git'
alias F='{ g ls *.cpp "*.h" *.hpp | parallel clang-format -i {} && g ls *.py | parallel ruff format {} && g ls "*CMakeLists.txt" | parallel cmake-format -i {}; g ls *.sh | parallel shfmt -i 4 -w {}; } > /dev/null 2>&1'
alias TD='run-clang-tidy-24 -j$(nproc) -fix \
  -allow-enabling-alpha-checkers \
  -p ./ -export-fixes clang-tidy.txt \
  -source-filter "^(?!.*/third_party/).*" \
  -header-filter ".*" \
  -exclude-header-filter "(^|/)third_party/"'
alias CC='cppcheck --check-level=exhaustive --inline-suppr --template=gcc -j32 --enable=all --inconclusive --project=compile_commands.json -ithird_party --suppress=missingIncludeSystem --suppress=unusedFunction --suppress=unusedPrivateFunction --suppress=missingInclude --suppress=noExplicitConstructor --suppress=*:*/third_party/* --suppress=*:third_party/* --cppcheck-build-dir=.cppcheck 2>cppcheck.txt'
alias lsi='timg --title -p sixel'
# shellcheck disable=SC2142  # $@ belongs to the function defined by this alias.
alias vdb='f(){ eval "vim -c \"au VimEnter * :Termdebug $@\""; unset -f f; }; f'
alias ls=lsd
alias claude='claude --dangerously-skip-permissions'
alias t='trans -b :zh-TW+en'

ulimit -n 65536

export EDITOR=nvim
export COLORTERM=truecolor

export NVM_DIR="$HOME/.nvm"
if [[ -s $NVM_DIR/nvm.sh ]]; then
    __bashrc_node() {
        # Keep the parent's active Node. A fresh shell can use an exact default.
        local version root
        if [[ $NVM_BIN == "$NVM_DIR"/versions/node/*/bin && $(type -P node) == "$NVM_BIN/node" ]]; then
            version=${NVM_BIN%/bin}
            version=${version##*/}
        elif [[ $PATH != *"$NVM_DIR/"* && -r $NVM_DIR/alias/default ]]; then
            version=$(<"$NVM_DIR/alias/default")
        fi
        version=v${version#v}
        root=$NVM_DIR/versions/node/$version

        # Let NVM resolve aliases, .nvmrc, missing versions and special modes.
        if [[ $# != 0 || $NVM_SYMLINK_CURRENT == true || ! $version =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ||
            ! -x $root/bin/node || -e $NVM_DIR/alias/$version || -e $NVM_DIR/alias/${version#v} ]]; then
            . "$NVM_DIR/nvm.sh"
            return
        fi

        . "$NVM_DIR/nvm.sh" --no-use
        if ! declare -F nvm_change_path nvm_die_on_prefix >/dev/null; then
            . "$NVM_DIR/nvm.sh"
            return
        fi
        PATH=$(nvm_change_path "$PATH" /bin "$root")
        if [[ -n $MANPATH ]] && type manpath &>/dev/null; then
            MANPATH=$(nvm_change_path "$MANPATH" /share/man "$root")
            export MANPATH
        fi
        export PATH NVM_BIN="$root/bin" NVM_INC="$root/include/node"
        nvm_die_on_prefix 0 "nvm use --delete-prefix $version --silent" "$root"
    }
    __bashrc_node "$@"
    unset -f __bashrc_node
fi
[[ -s $NVM_DIR/bash_completion ]] && . "$NVM_DIR/bash_completion"

PROMPT_COMMAND="history -a"
eval "$(zoxide init bash)"

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
[[ -r "$HOME/.grok/completions/bash/grok.bash" ]] && source "$HOME/.grok/completions/bash/grok.bash"
# <<< grok installer <<<

export PATH="/usr/local/cuda/bin:$PATH"
export CUDACXX="/usr/local/cuda/bin/nvcc"
export GTAGS_OPTIONS="--skip-symlink"
