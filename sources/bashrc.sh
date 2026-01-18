#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return


# PERSONAL ADDITIONS
alias ls='ls --color=auto --group-directories-first'
alias ip='ip --color=auto'
alias s='systemctl'
alias c='clear'
alias l='ls'
alias o='xdg-open'
alias r='ranger'
alias tetris='tetris -k "hkl pq"'
alias grep='grep --color'
# To free pagecache, dentries and inodes
alias memclear='echo "Pre clear:" && free -h && sync && echo "echo 3 > /proc/sys/vm/drop_caches" | sudo sh && echo -e "\nPast clear:" && free -h'

# Enable history appending instead of overwriting when exiting.
shopt -s histappend

# Personal scripts
PATH="$PATH:$HOME/.scripts"
PATH="$PATH:$HOME/bin"
# python pip packages
PATH=$PATH:/home/dddevnull/.local/bin
# jekyll
PATH=$PATH:/home/dddevnull/.local/share/gem/ruby/3.0.0/bin

### Adding color to man pages
# see man page less(1) @ --color for reference
# d     :   bold text,      u    :   underlined
# +y    :   add (+) yellow (y), etc.
# +Gg   :   add percentage
export MANPAGER="less --color=d+r --color=u+g +Gg"
export MANROFFOPT="-P -c"

# Ignore duplicte and space beginning lines
export HISTCONTROL=ignoreboth:erasedups


# Prints the amount of free memory in %
free_mem_ratio() {
    FREEMEM=$(awk '/MemFree/{print $2}' /proc/meminfo)
    TOTALMEM=$(awk '/MemTotal/{print $2}' /proc/meminfo)
    echo $((($FREEMEM*100/$TOTALMEM*100) / 100))
}
used_mem_ratio() {
    echo $((100-$(free_mem_ratio)))
}
right_prompt() {
    printf "%*s" $COLUMNS "right"
}


# with color
#PS1="\[\e[95m\]\u\[\e[0m\]@\[\e[95m\]\h\[\e[0m\] \$ \[\e[90m\]\w\[\e[0m\] "

# only path and color
#PS1="\e[95m \$ \e[0m\e[90m\w\e[0m\] "
# fixed version
PS1="\[\e[95m\] \$ \[\e[0m\]\[\e[90m\]\w\[\e[0m\] "

# funky
#PS1='\[\e[35m\]\u\[\e[39m\] ($(used_mem_ratio)%.Mem.used) \[\e[35m\]\h\[\e[39m\] \$ \[\e[34m\]\w\[\e[0m\] '

# Plain white
#PS1="$(free_mem_ratio)% \u@\h \$ \w "

# Prompt with text on the right side
#PS1='\[$(tput sc; right_prompt; tput rc)\]\u@\h \$ \w '

# Test if in xterm. Do nothing otherwise, or will be garbage
case $TERM in
    xterm*)
        # sets xterm window name to $PWD
        PROMPT_COMMAND='echo -ne "\033]0;`echo $PWD`\007"'
        #PROMPT_COMMAND='echo -ne "\033]0;`echo $RANDOM`\007"'
        ;;
    *)
        # do nothing here
        ;;
esac
