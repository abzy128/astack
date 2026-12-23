# astack

Agent skills I use every day, adapted from tstack (`~/dev/pingdotgg/tstack`,
https://github.com/t3dotgg/tstack). See `README.md` for what each skill does.

## Layout

- `skills/<name>/SKILL.md`: the skill. `agents/openai.yaml` holds Codex UI
  metadata.
- `skills/babysit-pr/scripts/`: `pr-wait` (GitHub, copied from tstack as-is),
  `mr-wait` (GitLab), `deploy-wait` (after merge, both forges). Python 3
  stdlib only.
- `skills/handoff/scripts/handoff-dir`: prints the machine-local folder for a
  repo's handoff notes. `handoff` writes there and `meta-thread` reads it.
- `scripts/lint-skills`: checks every skill (front matter, `openai.yaml`,
  links, scripts, README). CI runs it, `scripts/test-agent-shell`, and
  shellcheck on every PR (`.github/workflows/lint.yml`).
- `docs/`: per-harness machine setup notes (for example `docs/gemini.md`),
  plus usage reports in `docs/usage/`. Keep `README.md` short and link here.
- `scripts/claude-usage`: read-only report on Claude Code usage from local
  transcripts and T3 Code's thread DB. Reports go in `docs/usage/`, one file
  per run. `TODO.md` holds loose ends that aren't skills yet.
- `global/AGENTS.md`: my global agent instructions. `install.sh` links it to
  `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md`, so both agents read one
  file. Edit it here, never through those paths' old copies.
- `shell/`: the shell agents run commands in, separate from my own zsh (which
  nix-abzy owns). `env.sh` is shared; `codex/` is Codex's `ZDOTDIR`.
  `install.sh` links it to `~/.config/agent-shell`, so edits are live for
  every running agent. No secrets in it. Setup is in `README.md`.
- `scripts/test-agent-shell`: checks `shell/` in bash and zsh.
- `install.sh`: links every skill here, and every skill in
  `~/dev/bts/fair/fair-skills` when it's checked out, into `~/.agents/skills`
  and `~/.claude/skills`. It also links `global/AGENTS.md` and removes skill
  links whose target is gone. The links point at the checkouts, so edits are
  live as soon as they are saved.
- `update.sh`: pulls astack and fair-skills when they sit clean on their
  default branch, runs `install.sh`, then `npx skills update` for third-party
  skills. Run it when skills might be stale.

## What goes where

- **My own skills**, workflow or knowledge: `skills/` here. A knowledge skill
  holds its facts in `SKILL.md` (or `references/`) so agents don't have to go
  searching a separate docs repo.
- **ERG and FAIR skills**: `~/dev/bts/fair/fair-skills` (GitLab
  `fair/fair-skills`, its own `AGENTS.md`). It's a team repo, so no personal
  details there. Agents maintain it: branch, MR into `dev`, merge.
- **Third-party skills** (`cloudflare`, `wrangler`, `uv`, `find-skills`):
  `npx skills add -g`, tracked in `~/.agents/.skill-lock.json`. Don't copy
  them in here.
- **Instructions for every agent on every repo**: `global/AGENTS.md`. Keep it
  short; anything long or situational belongs in a skill.
- **How to develop one of my tools** (`ocvpn`, `tools/*`): that tool's own
  `AGENTS.md`. A skill here only covers using the tool from other work.

## Agents own this repo

Agents manage this repo end to end, the same way as `abzy128/abzy-pc`:

- `dev` is the default branch. Never commit to it directly.
- For each change, branch from the latest `dev` (`feat/...`, `fix/...`,
  `docs/...`), commit, push, and open a PR into `dev` with the `file-pr` skill.
- Edit in a worktree (`git worktree add -b <branch> ../astack.wt/<topic>
  origin/dev`), never in this checkout. The installed links point here, so a
  half-written skill on a feature branch is live for every other thread.
- Merge it yourself with a merge commit (`gh pr merge --merge
  --delete-branch`) once the change is proven and the lint check is green.
  Lint only checks shape, so the proof of behavior is yours. Then pull `dev`.
- Ask first only for things outside the repo: changing the installed links in
  a way that removes skills, or editing `~/.claude` or `~/.codex` files.

## Writing skills

- Keep tstack's voice: short sentences, imperative, no filler. Say what to do,
  then why when it isn't obvious.
- Every skill must work on both GitHub (`gh`) and GitLab (`glab`). The forge
  comes from the remote host.
- Keep the skill names (`file-pr`, `babysit-pr`, ...) stable. Other skills and
  my global instructions refer to them.
- This repo is public. Never commit secrets, tokens, internal IPs, personal
  emails, or sensitive internal logs. Internal hostnames and project names
  like `gitlab.erg.kz` and ERG/FAIR are fine.

## Testing

- Run `scripts/lint-skills` before every PR. Exit 1 lists each problem.
- `shell/`: run `scripts/test-agent-shell` on the Mac too, since CI has no
  Nix files. Then try it in real sessions before merging: `claude --settings`
  and `codex exec -c`, pointed at the worktree. Give Codex several commands,
  because it may run them without a login shell.
- Scripts: `python3 -m py_compile <script>`, then run them against real PRs,
  MRs, and merged commits. Only use read-only modes. Never merge, comment, or
  push to another repo while testing.
- `mr-wait` and `deploy-wait` need the ERG VPN for `gitlab.erg.kz` and its
  clusters (`ocvpn up egvpn`).
- Say in the PR what was tested on real data and what was not.

## Upstream

To pull in tstack changes, `git -C ~/dev/pingdotgg/tstack pull`, then
`git log <last synced>..` to see what's new. Last synced: `11e37a7`. Update
that hash in the same PR as the port, even when nothing was worth taking. Port the idea, not the text: these skills diverged on purpose
(GitLab support, deploy verification, attribution format, no `council` or
`takeover`).

Some skills port ideas from pstack (https://github.com/cursor/plugins, folder
`pstack`). README's "Ideas from pstack" lists them. Last read: `792440e`.
Same rule: the idea, not the text. Its shipping and babysit rules contradict
these, and it has no GitLab or deploy support, so never install it alongside.
