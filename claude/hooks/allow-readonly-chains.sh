#!/bin/sh
# PreToolUse hook (Bash): auto-allow a chained command only if EVERY segment is read-only.
# Anything else prints nothing, so the normal permission flow runs.
# shortcut: splits on separators without parsing quotes. A quoted separator only makes more
# segments to check, so it fails closed. Add commands to the case list below when needed.
cmd=$(jq -r '.tool_input.command // empty') || exit 0
[ -n "$cmd" ] || exit 0

# Reject substitution, redirection, background jobs, newlines, and flags that run or write.
nl='
'
case "$cmd" in
  *'$('*|*'`'*|*'>'*|*'<'*|*"$nl"*|*--pre*|*-exec*|*-ok*|*-delete*|*-fprint*|*-fls*|*--output*|*--compress-program*|*' -o '*|*' -c '*) exit 0 ;;
esac
# A single & (background) is not allowed; && is fine.
case "$(printf '%s' "$cmd" | sed 's/&&//g')" in *'&'*) exit 0 ;; esac

ok=1
segs=$(printf '%s' "$cmd" | awk '{ gsub(/&&|\|\||;|\|/, "\n"); print }')
while IFS= read -r seg; do
  set -- $seg
  [ $# -gt 0 ] || continue
  case "$1" in
    cd|pwd|ls|cat|head|tail|wc|echo|rg|grep|find|jq|sort|uniq|true|sleep) ;;
    git)
      shift
      [ "$1" = "-C" ] && shift 2
      case "$1" in
        status|diff|log|show|rev-parse|ls-files|blame) ;;
        # branch only lists with these flags; a name, -D or -m would create, delete or rename
        branch) shift; for a; do case "$a" in -a|-r|-v|-vv|--all|--remotes|--list|--show-current) ;; *) ok=0 ;; esac; done ;;
        *) ok=0 ;;
      esac ;;
    *) ok=0 ;;
  esac
done <<EOF
$segs
EOF

[ "$ok" = 1 ] || exit 0
printf '%s\n' '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"allow","permissionDecisionReason":"every chain segment is read-only"}}'
