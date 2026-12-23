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
      "command(gh api)",

      "command(glab mr)",
      "command(glab issue)",
      "command(glab ci)",
      "command(glab label)",
      "command(glab repo view)",
      "command(glab api)",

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
      "command(gh api --method DELETE)",
      "command(gh api -X DELETE)",
      "command(glab issue delete)",
      "command(glab mr close)",
      "command(glab api --method DELETE)",
      "command(glab api -X DELETE)",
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

## T3 Code (`antigravity-acp`)

T3 Code runs Antigravity through `antigravity-acp` with its own provider
directory, so `~/.gemini/antigravity-cli/settings.json` does not apply to
T3 Code threads. T3 Code also overwrites `antigravity-acp/settings.json` on
startup. Put persistent rules in the provider's Shared scope instead, under
`userSettings.globalPermissionGrants`:

```text
~/.t3/userdata/providers/antigravity/<provider-hash>/config/config.json
```

Merge the `permissions` block from `~/.gemini/antigravity-cli/settings.json`
into that file (pick the active provider directory if more than one exists),
then restart T3 Code:

```sh
cfg="$HOME/.t3/userdata/providers/antigravity/<provider-hash>/config/config.json"
tmp=$(mktemp)
base='{}'; [ -s "$cfg" ] && base=$(cat "$cfg")
jq --argjson base "$base" '$base * {userSettings: (($base.userSettings // {}) * {globalPermissionGrants: .permissions})}' \
  ~/.gemini/antigravity-cli/settings.json > "$tmp" && mv "$tmp" "$cfg"
```

## Notes

- Precedence is `Deny > Ask > Allow`, so `ask` entries override broader `allow`
  prefixes. Add `command(gh pr merge)` / `command(glab mr merge)` to `ask` if
  you want merge confirmation.
- Add `read_file(/opt/homebrew)` to `allow` if Homebrew tools hit sandbox
  errors.
- Keep secrets out of `~/.config/git` when allowing it read-only.
- `command(...)` matches token prefixes: `cd <repo> && git push` matches
  `command(git push)`, while `git -C <repo> push` does not. For the same
  reason, `command(glab api --method DELETE)` only catches calls where
  `--method DELETE` comes right after `glab api`.
- Antigravity checks every command in a pipeline (`cmd1 | cmd2`) against
  `allow`. Piping an allowlisted write like `glab api --method POST ... | cat`
  without `command(cat)` in `allow` falls back to `auto` mode and prompts on
  every call.
- Antigravity runs commands in a `TERM=dumb` PTY without `shell/env.sh`, so an
  inherited `PAGER=less -R` makes `glab` hang (`WARNING: terminal is not fully
  functional`). Set `glab config set --global glab_pager cat` (not `""`, which
  falls back to `PAGER` / `less`) so `glab` prints directly without needing
  `| cat`.
