# Shared by the interactive Bash and Zsh prompts.
_kube_prompt_update() {
    local context config label timeout_command
    _kube_prompt_segment=

    if ! context=$(command kubectl config current-context 2>/dev/null) || [ -z "$context" ]; then
        _kube_prompt_last_context=
        return 0
    fi

    config=${KUBECONFIG:-$HOME/.kube/config}
    if [ "$context" != "${_kube_prompt_last_context-}" ] ||
        [ "$config" != "${_kube_prompt_last_config-}" ] ||
        [ "$SECONDS" -ge "${_kube_prompt_check_after:-0}" ]; then
        _kube_prompt_last_context=$context
        _kube_prompt_last_config=$config
        _kube_prompt_connected=

        # GNU coreutils uses gtimeout on macOS. Skip the probe if neither is installed.
        if command -v gtimeout >/dev/null 2>&1; then
            timeout_command=gtimeout
        elif command -v timeout >/dev/null 2>&1; then
            timeout_command=timeout
        fi
        if [ -n "${timeout_command:-}" ] &&
            command "$timeout_command" --kill-after=0.25s 1s kubectl --context "$context" \
            --request-timeout=1s get --raw /version </dev/null >/dev/null 2>&1; then
            _kube_prompt_connected='☸ '
        fi
        _kube_prompt_check_after=$((SECONDS + 30))
    fi

    label=${context//[[:cntrl:]]/}
    _kube_prompt_segment="[${_kube_prompt_connected}${label}]"
}
