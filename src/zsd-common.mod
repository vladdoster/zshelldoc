# This file is double-licensed under GPLv3 and MIT (see LICENSE file)

# Shared helper library, concatenated into every zsd binary by the Makefile.
# It contains function definitions ONLY - no top-level side effects - so it is
# safe to include regardless of the caller's emulation or option state.

# Initialise the c_* colour variables used by all message helpers. Honours
# $ZSD_NOANSI (set from -n/--noansi): when non-empty every colour var is empty,
# so messages render as plain text. This is the single source of truth for
# colour, replacing the old per-file array-clearing blocks that only ever
# disabled the legacy $fg[...] style and left %F{...} coloured.
#
# The c_* vars hold *pre-expanded* escape sequences (prompt-expanded here once),
# so the helpers emit them with `print -r` and never run `print -P` over the
# message data - a filename or name containing `%` (e.g. `a%F{red}b.zsh` or a
# `%(...)` prompt-ternary) must not be interpreted as a prompt escape.
zsd::init-colors() {
    if [[ -n $ZSD_NOANSI ]]; then
        typeset -g c_red= c_green= c_blue= c_cyan= c_yellow= c_magenta= \
                   c_bold= c_rst= c_brst=
    else
        typeset -g c_red='%F{red}' c_green='%F{green}' c_blue='%F{blue}' \
                   c_cyan='%F{cyan}' c_yellow='%F{yellow}' c_magenta='%F{magenta}' \
                   c_bold='%B' c_rst='%f' c_brst='%b'
        # Expand each in its own subshell: sequential ${(%)} in one shell shares
        # colour state, so %B would inherit the previously-expanded %F{...}.
        local k
        for k in c_red c_green c_blue c_cyan c_yellow c_magenta c_bold c_rst c_brst; do
            typeset -g $k="$(print -Pn -- "${(P)k}")"
        done
    fi
}

# Error: always shown, red "Error:" prefix, to stderr.
zsd::error() { print -r -u2 -- "${c_red}Error:${c_rst} $*" }

# Warning: shown unless quiet (verbose overrides quiet), yellow prefix, stderr.
zsd::warn() {
    [[ -z $OPT_QUIET || -n $OPT_VERBOSE ]] || return 0
    print -r -u2 -- "${c_yellow}Warning:${c_rst} $*"
}

# Info/status line: blue "==>" prefix, stdout. Visibility is decided by the
# caller; embed highlights with the c_* vars, e.g.
#   zsd::info "Found ${c_green}$n${c_rst} functions"
zsd::info() { print -r -- "${c_blue}==>${c_rst} $*" }

# Pass banner: leading blank line + cyan "==>" prefix, stdout.
zsd::pass() { print -rl -- "" "${c_cyan}==>${c_rst} $*" }

# Validate an input file: warn and return non-zero if missing or unreadable.
zsd::validate-file() {
    local f=$1
    [[ -f $f ]] || { zsd::warn "File $f not found, skipping"; return 1 }
    [[ -r $f ]] || { zsd::warn "File $f unreadable, skipping"; return 1 }
    return 0
}

# Count the lines in $1 (a possibly multi-line blob), ignoring a single
# trailing newline. Prints the raw count.
line_count() {
    local -a list
    list=( "${(@f)1}" )
    local count=${#list}
    [[ $1 = *$'\n' ]] && (( -- count ))
    print -r -- $count
}

# vim: set expandtab filetype=zsh shiftwidth=4 softtabstop=4 tabstop=4:
