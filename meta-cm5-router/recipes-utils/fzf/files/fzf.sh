export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border"

__fzf_history__() {
    local selected

    selected=$(
        history |
        tac |
        awk '!seen[$0]++' |
        fzf |
        sed 's/^ *[0-9]\+ *//'
    )

    READLINE_LINE="$selected"
    READLINE_POINT=${#READLINE_LINE}
}

bind -x '"\C-r": __fzf_history__'
