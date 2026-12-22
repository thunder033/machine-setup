#!/usr/bin/env python3
# Self-check for allow-readonly-chains.sh. Run: python3 -I test-allow-readonly-chains.py
import json
import os
import subprocess
import sys

HOOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), "allow-readonly-chains.sh")

ALLOW = [
    "ls -la | head -60 && echo '--- x' && git status --short",
    "find .claude -maxdepth 3 2>/dev/null | head -50",
    "git status --short 2>&1; echo ---; cat .mcp.json",
    "jq -c 'select(.type==\"a\")' f.jsonl | sort | uniq -c | sort -rn | head -20",
    "jq -e '.permissions.allow | length' settings.json",
    "grep -E 'failed|passed|flaky' log.txt | head",
    "grep -rn \"clientSecret\" apps libs --include='*.ts' | head -20",
    "wc -l < file.txt",
    "sed -n '395,450p' file.log",
    "sed -n '/Running/,$p' file.log",
    "sed 's/\\x1b\\[[0-9;]*m//g' file.log | grep -n failed",
    "git diff --stat main...HEAD | tail -15; git rev-list --count HEAD..main",
    "git merge-base --is-ancestor fda12e4a2 HEAD && echo yes || echo no",
    "git check-ignore -v .claude/settings.local.json",
    "node -v && ls apps | grep -E 'integration'",
    "cut -d: -f1 f | tr a-z A-Z",
    "which jq",
    "cat f | grep -n '-->'",
    "find . -maxdepth 4 \\( -name 'A.md' -o -name 'B.md' \\) -not -path './node_modules/*' 2>/dev/null",
]

PROMPT = [
    "rm file",
    "ln -s a b",
    "chmod +x f",
    "mkdir -p x",
    "ls > out.txt",
    "ls >> out.txt",
    "echo hi 2>out.txt",
    "cat f &> out.txt",
    "ls &",
    "ls | tee out.txt",
    "cat <<EOF\nhi\nEOF",
    "cat <(ls)",
    "echo $(rm x)",
    "echo `rm x`",
    "ls\nrm x",
    "for f in a b; do ls $f; done",
    "(ls)",
    "ls \\\\(rm x)",
    "find . \\( -exec rm {} \\; \\)",
    "FOO=1 ls",
    "env -u CI npm exec nx -- run a:test",
    "export PATH=/x:$PATH && ls",
    "find . -name x -exec rm {} \\;",
    "find . -delete",
    "find . -fprint out.txt",
    "sort -o out.txt in.txt",
    "sort --output=out.txt in.txt",
    "uniq in.txt out.txt",
    "rg --pre ./x foo",
    "sed -i 's/a/b/' f",
    "sed -n 'w out.txt' f",
    "sed 's/a/b/w out.txt' f",
    "sed 's/a/b/e' f",
    "awk 'BEGIN{system(\"rm x\")}'",
    "xargs rm",
    "node script.js",
    "git push",
    "git branch newname",
    "git branch -D old",
    "git diff --output=out.txt",
    "git -c core.pager=x log",
    "git config user.name x",
    "echo 'unbalanced",
    "",
]


def allowed(cmd):
    p = subprocess.run([sys.executable, "-I", HOOK], input=json.dumps({"tool_input": {"command": cmd}}),
                       capture_output=True, text=True)
    assert p.returncode == 0 and not p.stderr, (cmd, p.stderr)
    return "allow" in p.stdout


bad = [("should allow", c) for c in ALLOW if not allowed(c)] + \
      [("should prompt", c) for c in PROMPT if allowed(c)]
for what, c in bad:
    print(f"FAIL {what}: {c!r}")
print(f"{len(ALLOW) + len(PROMPT) - len(bad)}/{len(ALLOW) + len(PROMPT)} ok")
sys.exit(1 if bad else 0)
