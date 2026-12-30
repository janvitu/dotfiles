#!/bin/bash
# Claude Code PreToolUse hook: blocks MCP tools and WebFetch whose input mentions
# a secret file. These tools run outside the sandbox and ignore Read deny rules.
# Exit code 2 blocks the call. Broken input or a missing jq fails the test, so it blocks too.

pattern='\.(env|key|p12|pfx|ssh|gnupg|netrc|npmrc)(?![a-z0-9_])|\B\.aws\b|key\.pem|privkey|id_(rsa|ecdsa|ed25519)|\.kamal/secrets|config/gcloud|\.claude/\.credentials'

# process.env and import.meta.env are JavaScript, not files.
jq -e --arg p "$pattern" '.tool_input // error | tostring | gsub("\\b(process|import\\.meta)\\.env(?=[.\\[])"; "") | test($p; "i") | not' >/dev/null || {
	echo "Blocked: the input mentions a secret file (.env, private key, ~/.ssh, ~/.aws, ...) or could not be checked." >&2
	exit 2
}
