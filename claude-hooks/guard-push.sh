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
cmd="$(jq -r '.tool_input.command // ""' <<<"$input")" || exit 1   # settings block on failure
cwd="$(jq -r '.cwd // ""' <<<"$input")"

# Not a git push (also matches `git -C dir push`): let the normal rules decide.
grep -Eq '(^|[^[:alnum:]_.-])git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+push([^[:alnum:]_-]|$)' <<<"$cmd" || exit 0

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

# 1. The target can't be read from the command: another repo or branch,
#    all branches at once, or shell expansion.
grep -Eq '(^|[^[:alnum:]_.-])(cd|pushd|checkout|switch|-C|--git-dir|--work-tree|--all|--branches|--mirror)([^[:alnum:]_-]|$)|GIT_DIR|[$`{\\]|[[:space:]]\+?:([[:space:]]|$)' <<<"$cmd" \
	&& ask "git push whose target branch can't be checked (list: $protected)"

# 2. The command names a protected branch:
#    git push origin main | HEAD:main | +main | refs/heads/main
for tok in $cmd; do
	tok="${tok//[\"\']/}"          # drop quotes
	tok="${tok%%[;&|)]*}"          # cut at ; & | )
	tok="${tok#+}"                 # force-push marker
	dst="${tok##*:}"               # refspec src:dst -> dst
	dst="${dst#refs/}"
	dst="${dst#heads/}"
	is_protected "$dst" && ask "git push names protected branch '$dst' (list: $protected)"
done

# 3. You're on a protected branch, or yours pushes to one
#    (bare `git push`, `git push origin HEAD`, `git push -u origin`).
branch="$(git -C "$cwd" symbolic-ref --quiet --short HEAD 2>/dev/null)"
target="$(git -C "$cwd" rev-parse --abbrev-ref '@{push}' 2>/dev/null)"
for b in "$branch" "${target#*/}"; do
	[ -n "$b" ] && is_protected "$b" \
		&& ask "git push while on protected branch '$b' (list: $protected)"
done

exit 0
