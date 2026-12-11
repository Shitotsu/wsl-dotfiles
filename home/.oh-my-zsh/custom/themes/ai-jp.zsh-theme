
# ==========================================
# AI JP - Custom Oh My Zsh Theme
# ==========================================

# Load high precision clock
zmodload zsh/datetime

# Enable dynamic prompt expansion
setopt PROMPT_SUBST

# Variables
typeset -g AI_JP_START_TIME=""
typeset -g AI_JP_DURATION="0.00s"

# Executed right before a command runs
_ai_jp_preexec() {
    AI_JP_START_TIME=$EPOCHREALTIME
}

# Executed before the next prompt appears
_ai_jp_precmd() {
    if [[ -n "$AI_JP_START_TIME" ]]; then
        local elapsed
        elapsed=$(( EPOCHREALTIME - AI_JP_START_TIME ))

        AI_JP_DURATION=$(printf "%.2fs" "$elapsed")
        AI_JP_START_TIME=""
    fi
}

# ==========================================
# Git Branch Indicator
# ==========================================

_ai_jp_git_branch() {
    local branch

    branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) ||
        branch=$(git rev-parse --short HEAD 2>/dev/null) ||
        return

    printf ' %%F{magenta}⎇ %s%%f' "$branch"
}

_ai_jp_kube_context() {
    if [[ -n "$_kube_prompt_segment" ]]; then
        printf ' %%F{cyan}%s%%f' "${_kube_prompt_segment//\%/%%}"
    fi
}

# Register hooks
autoload -Uz add-zsh-hook
add-zsh-hook preexec _ai_jp_preexec
add-zsh-hook precmd _ai_jp_precmd

# Prompt Colors
# Gray   : Current time
# Blue   : Username
# Pink   : Japanese Ai (愛)
# Green  : Current directory
# Yellow : Command execution time
# Red    : Dollar sign

PROMPT='%F{245}%D{%H:%M:%S}%f %F{blue}%n%f %F{magenta}愛%f %F{green}%~%f$(_ai_jp_git_branch)$(_ai_jp_kube_context) %F{yellow}${AI_JP_DURATION}%f
%B%F{red}$%f%b '

# Disable right prompt
RPROMPT=''
