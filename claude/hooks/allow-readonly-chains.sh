#!/usr/bin/env python3
# PreToolUse hook (Bash): auto-allow a command chain only if EVERY segment is read-only.
# Anything else prints nothing, so the normal permission flow runs.
# Kept as .sh so the settings.json path and the ~/.claude/hooks symlink stay the same.
# shortcut: shlex tokens, not a full shell parser. Anything it cannot place (subshell,
# heredoc, background job, unknown redirect, unknown command) fails closed to the prompt.
import json
import re
import shlex
import sys

SEPARATORS = {"&&", "||", ";", "|"}
PLAIN = {"cd", "pwd", "ls", "cat", "head", "tail", "wc", "echo", "grep", "jq", "sort",
         "uniq", "true", "sleep", "cut", "tr", "which", "rg", "find", "sed", "node", "git"}
GIT = {"status", "diff", "log", "show", "rev-parse", "ls-files", "blame", "rev-list",
       "merge-base", "check-ignore", "ls-tree", "describe", "shortlog", "cat-file", "name-rev"}
FIND_BAD = {"-exec", "-execdir", "-ok", "-okdir", "-delete", "-fprint", "-fprint0", "-fprintf", "-fls"}
BRANCH_OK = {"-a", "-r", "-v", "-vv", "--all", "--remotes", "--list", "--show-current"}
OPERATOR = re.compile(r"[<>&|;()]+")
# sed scripts: print an address range, or one s/// with only g/p/I/digit flags (no w or e).
SED_PRINT = re.compile(r"(\d+|\$|/[^/]*/)(,(\d+|\$|/[^/]*/))?p")
SED_SUBST = re.compile(r"s(.)(?:(?!\1).)*\1(?:(?!\1).)*\1[gpI0-9]*")


def segments(cmd):
    """Split into argv lists, dropping safe redirects. None means 'not provably safe'."""
    # find's \( \) would tokenise like a subshell paren; a bare ( or ) still fails closed.
    cmd = re.sub(r"(?<!\\)\\([()])", lambda m: "PAREN_OPEN" if m[1] == "(" else "PAREN_CLOSE", cmd)
    lex = shlex.shlex(cmd, posix=True, punctuation_chars=True)
    lex.whitespace_split = True
    lex.commenters = ""
    toks, out, cur, i = list(lex), [], [], 0
    while i < len(toks):
        t = toks[i]
        nxt = toks[i + 1] if i + 1 < len(toks) else None
        if t in SEPARATORS:
            out.append(cur)
            cur = []
        elif t in (">", ">>"):  # only to /dev/null
            if nxt != "/dev/null":
                return None
            i += 1
        elif t == ">&":  # only fd duplication, as in 2>&1
            if nxt not in ("1", "2"):
                return None
            i += 1
        elif t == "<":  # reading a file is safe; heredocs and <( ) are not
            if nxt is None or OPERATOR.fullmatch(nxt):
                return None
            i += 1
        elif OPERATOR.fullmatch(t):
            return None
        else:
            cur.append(t)
        i += 1
    out.append(cur)
    return [s for s in out if s]


def readonly(argv):
    cmd, args = argv[0], argv[1:]
    if cmd not in PLAIN:
        return False
    if cmd == "git":
        if args[:1] == ["-C"]:
            args = args[2:]
        if not args or any(a.startswith(("--output", "--ext-diff")) for a in args):
            return False
        if args[0] == "branch":
            return all(a in BRANCH_OK for a in args[1:])
        return args[0] in GIT
    if cmd == "find":
        return not FIND_BAD & set(args)
    if cmd == "sort":
        return not any(a.startswith(("-o", "--output", "--compress-program")) for a in args)
    if cmd == "rg":
        return not any(a.startswith(("--pre", "--hostname-bin")) for a in args)
    if cmd == "uniq":  # a second positional argument is an output file
        return len([a for a in args if not a.startswith("-")]) <= 1
    if cmd == "node":
        return args in (["-v"], ["--version"])
    if cmd == "sed":
        flags = [a for a in args if a.startswith("-") and len(a) > 1]
        rest = [a for a in args if a not in flags]
        return (all(f in ("-n", "-E", "-r") for f in flags) and bool(rest)
                and bool(SED_PRINT.fullmatch(rest[0]) or SED_SUBST.fullmatch(rest[0])))
    return True


def main():
    try:
        cmd = json.load(sys.stdin)["tool_input"]["command"]
        # Substitution and multi-line commands stay on the normal prompt, even inside quotes.
        if not cmd or any(b in cmd for b in ("$(", "`", "\n")):
            return
        segs = segments(cmd)
    except (ValueError, KeyError, TypeError):  # bad JSON, no command, unbalanced quotes
        return
    if not segs or not all(readonly(s) for s in segs):
        return
    print(json.dumps({"hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "permissionDecision": "allow",
        "permissionDecisionReason": "every chain segment is read-only"}}))


if __name__ == "__main__":
    main()
