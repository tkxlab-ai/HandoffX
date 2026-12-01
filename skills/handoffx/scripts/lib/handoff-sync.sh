#!/bin/bash
# handoff-sync.sh — shared names for the cross-machine backup directory.
#
# .agent-sessions-sync-hx/ is a BACKUP and a cross-machine reading area, never
# a client's runtime directory (Boss 2026-11-22): each machine writes only
# machines/<its name>/ (one writer per file, so Syncthing never sees two
# machines editing the same file), and recall only reads the others.
# Sourced by sync-memory.sh (writer) and handoff-runtime.sh (recall reader).

HX_SYNC_DIR=".agent-sessions-sync-hx"

# hx_machine_name — this machine's directory name: LocalHostName on macOS,
# short hostname elsewhere; lowercased, anything outside [a-z0-9-] becomes '-'.
# HX_SYNC_MACHINE overrides it (tests, or a machine whose hostname changes).
hx_machine_name() {
    local n="${HX_SYNC_MACHINE:-}"
    if [ -z "$n" ]; then
        n=$(scutil --get LocalHostName 2>/dev/null) || n=""
        [ -n "$n" ] || n=$(hostname -s 2>/dev/null) || n=""
    fi
    n=$(printf '%s' "$n" | tr '[:upper:]' '[:lower:]' | LC_ALL=C sed -e 's/[^a-z0-9-]/-/g' -e 's/--*/-/g' -e 's/^-//' -e 's/-$//')
    [ -n "$n" ] || return 1
    printf '%s\n' "$n"
}

# hx_client_session — "<client> <session>" for the agent shell this runs in (T8).
# Innermost client first: a client started from another client's terminal
# inherits the outer one's variables (agy from a Claude Code shell has CLAUDECODE).
# Variable names checked 2026-12-01 in each client; values are never logged.
# CODEX_COMPANION_SESSION_ID belongs to a Claude Code plugin, not to Codex.
hx_client_session() {
    local client=unknown session=''
    if [ -n "${ANTIGRAVITY_AGENT:-}${ANTIGRAVITY_CONVERSATION_ID:-}" ]; then
        client=antigravity; session=${ANTIGRAVITY_CONVERSATION_ID:-}
    elif [ -n "${CODEX_THREAD_ID:-}${CODEX_SESSION_ID:-}" ]; then
        client=codex; session=${CODEX_SESSION_ID:-${CODEX_THREAD_ID:-}}
    elif [ -n "${OPENCODE_SESSION_ID:-}${OPENCODE:-}" ]; then
        client=opencode; session=${OPENCODE_SESSION_ID:-}
    elif [ -n "${GEMINI_CLI:-}" ]; then
        client=gemini-cli
    elif [ -n "${CLAUDECODE:-}${CLAUDE_CODE_SESSION_ID:-}" ]; then
        client=claude-code; session=${CLAUDE_CODE_SESSION_ID:-}
    fi
    case "$session" in ''|*[!A-Za-z0-9._:-]*) session=unknown ;; esac
    [ "${#session}" -le 128 ] || session=unknown
    printf '%s %s\n' "$client" "$session"
}
