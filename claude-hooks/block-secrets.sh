#!/bin/bash
# Claude Code PreToolUse hook: blocks MCP tools and WebFetch whose input
# references a secret file (.env, private keys, ~/.ssh). These tools run
# outside the sandbox and ignore Read deny rules, so they need this guard.
# Exit code 2 blocks the call and shows stderr to Claude.

input="$(cat)"
tool="$(jq -r '.tool_name // ""' <<<"$input")"
args="$(jq -c '.tool_input // {}' <<<"$input")"

pattern='\.env([^A-Za-z0-9_]|$)|\.env\.[A-Za-z0-9_]|\.(key|p12|pfx)([^A-Za-z0-9_]|$)|key\.pem|privkey|\.ssh(/|$|[^A-Za-z0-9_])|\.kamal/secrets'

if grep -Eiq -- "$pattern" <<<"$args"; then
	echo "Blocked: $tool input references a secret file (.env, private key or ~/.ssh). Reading secrets is not allowed." >&2
	exit 2
fi
exit 0
