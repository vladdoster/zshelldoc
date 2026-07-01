# This file is double-licensed under GPLv3 and MIT (see LICENSE file)

# Shared function-boundary state machine for zsd-transform and zsd-detect,
# concatenated into both binaries by the Makefile. Function definitions ONLY -
# no top-level side effects, no `emulate`/`setopt`, so the machine inherits the
# caller's option scope (notably `extended_glob`, on which every pattern below
# depends).
#
# The machine is split by the per-token tool action into a head (`zsd::scan-pre`)
# and a tail (`zsd::scan-post`); the caller runs: scan-pre -> action -> scan-post.
# Both operate on the caller's loop locals via zsh dynamic scoping (same idiom as
# `zsd-process-buffer` setting ZSD_PB_*): they declare NOTHING local, so every
# name resolves to the caller's `local`/`integer` binding. Contract - the caller
# must declare all of:
#   depth prev_depth fun_depth anon_depth at_command cur_fun next_fun prev_fun
#   nested_fun next_nested_fun prev_nested_fun descentff descentfa fun_name
#   preamble preamble_comment fun_stack_depths funs
#   token spaces next_token next_spaces prev_token prev_spaces
# and set token/spaces/next_token/next_spaces before scan-pre and prev_* after
# scan-post. `TOKEN_TYPES` is a global (token-types.mod).

# Machine head: classify the current token, track function boundaries and depth,
# accumulate function bodies / preamble, and raise the `at_command` gate.
zsd::scan-pre() {
    cur_fun=0 prev_fun=0 descentff=0 descentfa=0
    nested_fun=0 prev_nested_fun=0
    (( next_fun )) && {
        next_fun=0 cur_fun=1 prev_fun=0 anon_depth=-1
    }
    (( next_nested_fun )) && {
        next_nested_fun=0 nested_fun=1 prev_nested_fun=0
    }
    if [[ $token = function && $fun_depth -lt 0 && $anon_depth -lt 0 ]]; then
        next_fun=1 cur_fun=0 prev_fun=0 anon_depth=-1
    elif [[ $token = "()" && $fun_depth -lt 0 && $anon_depth -lt 0 ]]; then
        if [[ $spaces = [[:blank:]]#([^\\]|)$'\n'* || -z $prev_token || ${TOKEN_TYPES[$prev_token]} = [1234] ]]; then
            next_fun=0 cur_fun=0 prev_fun=0 anon_depth=$depth
        else
            next_fun=0 cur_fun=0 prev_fun=1 anon_depth=-1
        fi
    elif [[ $token = function ]]; then
        next_nested_fun=1 nested_fun=0 prev_nested_fun=0
    elif [[ $token = "()" && $nested_fun -eq 0 && $depth -gt $fun_stack_depths[-1] ]]; then
        if [[ $spaces != [[:blank:]]#([^\\]|)$'\n'* && -n $prev_token && ${TOKEN_TYPES[$prev_token]} != [1234] ]]; then
            next_nested_fun=0 nested_fun=0 prev_nested_fun=1
        fi
    elif [[ $token = "{" ]]; then
        (( ++ depth ))
    elif [[ $token = "}" ]]; then
        (( -- depth ))
    fi
    if (( cur_fun )); then
        fun_name=$token
        fun_depth=$depth
        fun_stack_depths+=($depth)
    elif (( prev_fun )); then
        fun_name=$prev_token
        fun_depth=$depth
        fun_stack_depths+=($depth)
    fi
    if (( nested_fun + prev_nested_fun )); then
        fun_stack_depths+=($depth)
    fi
    if (( fun_depth >= 0 && depth == (fun_depth + 1) )) && [[ $token = "{" ]]; then
        :
    elif (( fun_depth >= 0 && depth > fun_depth )); then
        if [[ $token != [[:blank:]]#\#* ]]; then
            funs[$fun_name]+=${spaces}${token}
        fi
        if (( ${#fun_stack_depths} > 0 && depth == fun_stack_depths[-1] && prev_depth == fun_stack_depths[-1] + 1 )); then
            fun_stack_depths[-1]=()
        fi
    elif (( anon_depth >= 0 && depth > anon_depth )); then
        if (( ${#fun_stack_depths} > 0 && depth == fun_stack_depths[-1] && prev_depth == fun_stack_depths[-1] + 1 )); then
            fun_stack_depths[-1]=()
        fi
    elif (( fun_depth >= 0 && depth == fun_depth && prev_depth == fun_depth + 1 )); then
        descentff=1
    elif (( anon_depth >= 0 && depth == anon_depth && prev_depth == anon_depth + 1 )); then
        descentfa=1
    fi
    if (( anon_depth >= 0 && fun_depth < 0 )); then
        [[ $token != [[:blank:]]#\#* ]] && preamble+=${spaces}${token}  || preamble_comment+=${spaces}${token}
    fi
    if [[ $spaces = [[:blank:]]#([^\\]|)$'\n'* || -z $prev_token || ${TOKEN_TYPES[$prev_token]} = [1234] ]]; then
        if [[ $spaces != [[:blank:]]#"\\"(|$'\r')$'\n'[[:blank:]]# || ${TOKEN_TYPES[$prev_token]} = [1234] ]]; then
            at_command=1
        fi
    fi
}

# Machine tail: resolve a function/anon-function descent detected in scan-pre and
# accumulate the trailing preamble token.
zsd::scan-post() {
    if (( descentfa )); then
        anon_depth=-1
    elif (( descentff )); then
        fun_name=
        fun_depth=-1
        fun_stack_depths[-1]=()
    elif (( next_fun == 0 && cur_fun == 0 && prev_fun == 0 && anon_depth < 0 && fun_depth < 0 )); then
        if [[ $next_token != "()" || $next_spaces = [[:blank:]]#([^\\]|)$'\n'* || ${TOKEN_TYPES[$token]} = [34] ]]; then
            [[ $token != [[:blank:]]#\#* ]] && preamble+=${spaces}${token}  || preamble_comment+=${spaces}${token}
        fi
    fi
}

# vim: set expandtab filetype=zsh shiftwidth=4 softtabstop=4 tabstop=4:
