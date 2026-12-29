#!/usr/bin/env bash
# Sweep zero-byte stub files leaked by the Claude Code sandbox on WSL2
# (anthropics/claude-code#26722). Only deletes EMPTY regular files with
# exact stub names in the project root — never real content, never dirs.
d="${CLAUDE_PROJECT_DIR:-$PWD}"
/usr/bin/find "$d" -maxdepth 1 -type f -empty \( \
    -name '.env' -o -name '.env.*' \
    -o -name '.npmrc' -o -name '.yarnrc' -o -name '.yarnrc.yml' \
    -o -name 'package.json' -o -name 'package-lock.json' \
    -o -name 'yarn.lock' -o -name 'pnpm-lock.yaml' \
    -o -name 'bunfig.toml' -o -name '.gitmodules' \
    -o -name '.bashrc' -o -name '.bash_profile' -o -name '.profile' \
    -o -name '.zshrc' -o -name '.zprofile' \
    -o -name '.gitconfig' -o -name '.ripgreprc' -o -name '.mcp.json' \
    -o -name '.idea' -o -name '.github' -o -name 'scripts' \
    \) -delete 2>/dev/null
# Same leak inside the repo's .git (anthropics/claude-code#105401): a commondir
# holding only "." — gitstatusd (p10k) cannot open the repo while it is there,
# so the prompt loses its git segment. Git reads "." as the git dir itself, so
# removing it changes nothing for git. Exact stub only; a real linked worktree
# has .git as a file and a commondir with a longer path. Only when the session
# process exits (event JSON on stdin; any other event, an unknown or missing
# reason, or bad input skips): at SessionStart, /clear and /resume its commands
# can still be running, and a git command dies if commondir vanishes between
# its check and its read.
if [ ! -t 0 ] && [ -f "$d/.git/commondir" ] && /usr/bin/timeout 1 /usr/bin/python3 -I -c '
import json, sys
def reject(_):
    raise ValueError
ev = json.load(sys.stdin.buffer, parse_constant=reject)
ok = isinstance(ev, dict) and ev.get("hook_event_name") == "SessionEnd"
sys.exit(0 if ok and ev.get("reason") in ("logout", "prompt_input_exit", "other") else 1)
' 2>/dev/null; then
    /usr/bin/find "$d/.git" -mindepth 1 -maxdepth 1 -type f -name 'commondir' \
        -size 1c -exec /usr/bin/grep -qxF . {} \; -delete 2>/dev/null || true
fi
exit 0
