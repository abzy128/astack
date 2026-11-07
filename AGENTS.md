# astack

Agent skills I use every day, adapted from tstack (`~/dev/oss/tstack`,
https://github.com/t3dotgg/tstack). See `README.md` for what each skill does.

## Layout

- `skills/<name>/SKILL.md`: the skill. `agents/openai.yaml` holds Codex UI
  metadata.
- `skills/babysit-pr/scripts/`: `pr-wait` (GitHub, copied from tstack as-is),
  `mr-wait` (GitLab), `deploy-wait` (after merge, both forges). Python 3
  stdlib only.
- `scripts/lint-skills`: checks every skill (front matter, `openai.yaml`,
  links, scripts, README). CI runs it and `shellcheck install.sh` on every PR
  (`.github/workflows/lint.yml`).
- `install.sh`: links every skill into `~/.agents/skills` and
  `~/.claude/skills`. The links point here, so edits are live as soon as they
  are saved.

## Agents own this repo

Agents manage this repo end to end, the same way as `abzy128/abzy-pc`:

- `dev` is the default branch. Never commit to it directly.
- For each change, branch from the latest `dev` (`feat/...`, `fix/...`,
  `docs/...`), commit, push, and open a PR into `dev` with the `file-pr` skill.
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
- No secrets, tokens, internal IPs, or personal emails. Internal hostnames
  like `gitlab.erg.kz` are fine; the repo is private.

## Testing

- Run `scripts/lint-skills` before every PR. Exit 1 lists each problem.
- Scripts: `python3 -m py_compile <script>`, then run them against real PRs,
  MRs, and merged commits. Only use read-only modes. Never merge, comment, or
  push to another repo while testing.
- `mr-wait` and `deploy-wait` need the ERG VPN for `gitlab.erg.kz` and its
  clusters (`ocvpn up egvpn`).
- Say in the PR what was tested on real data and what was not.

## Upstream

To pull in tstack changes, `git -C ~/dev/oss/tstack pull` and diff the skill
you care about. Port the idea, not the text: these skills diverged on purpose
(GitLab support, deploy verification, attribution format, no `council` or
`takeover`).
