# Antigravity CLI (`agy`)

Per-machine configuration for running `agy` in `auto` mode on macOS with
Nix/nix-darwin without falling back to Turbo mode (`--dangerously-skip-permissions`).

## Why `auto` mode prompts too much on macOS + Nix

`agy`'s macOS `sandbox-exec` profile blocks executing
`/etc/profiles/per-user/$USER/bin/zsh` (and tools in `/nix/store`) and blocks
reading `~/.config/git/config`. In `auto` mode that causes sandboxed commands
to fail and retry outside the sandbox, triggering host permission prompts.

Network CLI tools (`gh`, `glab`, `git fetch`/`pull`/`push`) also run outside
the sandbox and prompt unless explicitly allowed.

## Baseline `permissions` config

Add this to `~/.gemini/antigravity-cli/settings.json` (or add rules live via
`/permissions`). Manual edits to `settings.json` require restarting `agy` to
take effect.

```json
{
  "permissions": {
    "allow": [
      "read_file(/nix)",
      "read_file(/etc/profiles)",
      "read_file(/run/current-system)",
      "read_file(/Users/abzy/.config/git)",

      "command(gh pr)",
      "command(gh issue)",
      "command(gh run)",
      "command(gh label)",
      "command(gh repo view)",

      "command(glab mr)",
      "command(glab issue)",
      "command(glab ci)",
      "command(glab label)",
      "command(glab repo view)",

      "command(git status)",
      "command(git diff)",
      "command(git log)",
      "command(git show)",
      "command(git branch)",
      "command(git checkout)",
      "command(git switch)",
      "command(git fetch)",
      "command(git pull)",
      "command(git push)",
      "command(git add)",
      "command(git commit)",
      "command(git rebase)",
      "command(git merge)",
      "command(git cherry-pick)",
      "command(git stash)",
      "command(git worktree)",
      "command(git rev-parse)",
      "command(git remote)",
      "command(git tag)"
    ],
    "ask": [
      "command(gh issue delete)",
      "command(gh pr close)",
      "command(glab issue delete)",
      "command(glab mr close)",
      "command(git push --force)",
      "command(git push -f)",
      "command(git push --force-with-lease)",
      "command(git reset --hard)",
      "command(git clean)",
      "command(git branch -D)"
    ]
  }
}
```

## Notes

- Precedence is `Deny > Ask > Allow`, so `ask` entries override broader `allow`
  prefixes. Add `command(gh pr merge)` / `command(glab mr merge)` to `ask` if
  you want merge confirmation.
- Add `read_file(/opt/homebrew)` to `allow` if Homebrew tools hit sandbox
  errors.
- Keep secrets out of `~/.config/git` when allowing it read-only.
- `command(...)` matches token prefixes: `cd <repo> && git push` matches
  `command(git push)`, while `git -C <repo> push` does not.
