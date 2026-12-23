# Codex

Per-machine settings in `~/.codex/config.toml`. Codex reads the file when a
session starts, so restart open sessions after a change. Use absolute paths;
`~` may not expand.

`install.sh` does not write this file: Codex rewrites it itself (plugins,
trusted projects), so apply these by hand or ask an agent to follow this page.

## Handoff notes folder (every machine)

`handoff` keeps its notes outside every repo, in
`~/.local/state/agent-handoffs/`. Codex's `workspace-write` sandbox refuses
writes there (`Operation not permitted`) until the folder is a writable root:

```toml
[sandbox_workspace_write]
writable_roots = ["/Users/abzy/.local/state/agent-handoffs"]
```

The home directory differs per machine (`/Users/<user>` on macOS,
`/home/<user>` on Linux). This adds the section with the right path, once:

```bash
cfg="$HOME/.codex/config.toml"
grep -q '^\[sandbox_workspace_write\]' "$cfg" ||
  printf '\n[sandbox_workspace_write]\nwritable_roots = ["%s/.local/state/agent-handoffs"]\n' "$HOME" >> "$cfg"
```

If the section already exists, it prints nothing and changes nothing. Add the
path to that section's `writable_roots` list by hand.

Check it from inside any git repo, in a new session:

```bash
codex exec --sandbox workspace-write \
  'Run this and report its output: mkdir -p "$(~/.agents/skills/handoff/scripts/handoff-dir)" && echo WROTE'
```

`WROTE` means it works. It leaves that repo's empty notes folder behind, which
is where its notes go anyway.

Without the setting nothing breaks: `handoff` puts the note's text in its
report instead of writing the file.

## Agent shell (Mac only)

Codex stays on zsh, with options that make it act like bash:

```toml
[shell_environment_policy.set]
ZDOTDIR = "/Users/abzy/.config/agent-shell/codex"
```

The reasons and the Claude Code half are in the README's
[Agent shell](../README.md#agent-shell) section. T3 Code on my Linux hosts
already uses bash, so they skip this.

## Tested

- macOS, Codex CLI 0.179: the sandbox blocks the folder without the setting
  and allows it with it.
- Linux: not tested yet.
