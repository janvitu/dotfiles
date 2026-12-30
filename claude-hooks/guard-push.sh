#!/bin/bash
# PreToolUse hook (Bash): ask before any `git push` to a protected branch.
#
# Protected list, first match wins:
#   1. git config in the repo:  git config claude.protectedBranches "main develop"
#   2. global git config:       git config --global claude.protectedBranches "main master"
#   3. built-in default:        main master
# Entries are space-separated and may be patterns, e.g. "main develop release/*".

set -f   # don't let patterns like release/* expand to file names

input="$(cat)"
cmd="$(jq -r '.tool_input.command // ""' <<<"$input")"
cwd="$(jq -r '.cwd // ""' <<<"$input")"

# Not a git push (also matches `git -C dir push`): let the normal rules decide.
grep -Eq '(^|[^[:alnum:]_.-])git([[:space:]]+-[cC][[:space:]]+[^[:space:]]+)*[[:space:]]+push([[:space:]]|$)' <<<"$cmd" || exit 0

[ -d "$cwd" ] || cwd="$PWD"

# git itself does the "repo first, then global" lookup.
protected="$(git -C "$cwd" config --get claude.protectedBranches 2>/dev/null)"
[ -n "$protected" ] || protected="main master"

ask() {
	jq -cn --arg r "$1" '{hookSpecificOutput: {
		hookEventName: "PreToolUse",
		permissionDecision: "ask",
		permissionDecisionReason: $r }}'
	exit 0
}

is_protected() {
	local p
	for p in $protected; do
		[[ "$1" == $p ]] && return 0   # unquoted $p = pattern match (release/*)
	done
	return 1
}

# 1. The command names a protected branch:
#    git push origin main | HEAD:main | +main | refs/heads/main
for tok in $cmd; do
	tok="${tok//[\"\']/}"          # drop quotes
	tok="${tok%%[;&|)]*}"          # cut at ; & | )
	tok="${tok#+}"                 # force-push marker
	dst="${tok##*:}"               # refspec src:dst -> dst
	dst="${dst#refs/heads/}"
	is_protected "$dst" && ask "git push names protected branch '$dst' (list: $protected)"
done

# 2. You're on a protected branch (bare `git push`, `git push origin HEAD`, `git push -u origin`).
branch="$(git -C "$cwd" symbolic-ref --quiet --short HEAD 2>/dev/null)"
[ -n "$branch" ] && is_protected "$branch" \
	&& ask "git push while on protected branch '$branch' (list: $protected)"

exit 0
