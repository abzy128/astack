# astack

My everyday agent skills for Claude Code and Codex. They're adapted from
Theo's [tstack](https://github.com/t3dotgg/tstack) for how I work: personal
projects on GitHub, and ERG/FAIR work on GitLab (`gitlab.erg.kz`), where
merging deploys to Kubernetes.

> [!NOTE]
> This repo is public to share ideas, not to be cloned and used as-is. It is
> heavily tailored to my workflow, machines, and tools (GitLab on
> `gitlab.erg.kz`, Kubernetes/Helm, Nix, Proton Pass, T3 Code). Browse it for
> patterns worth borrowing, then build your own stack instead of running
> someone else's config.

## Skills

| Skill | Say | What it does |
|---|---|---|
| `full-send` | "full send" | Takes a change all the way to a merged PR or MR with a verified deploy, with nobody watching. |
| `nihil-obstat` | "nihil obstat" | Same as `full-send`, but stops when the PR or MR is ready for me to merge. Latin for "nothing stands in the way". |
| `review-loop` | "review loop" | Reviews a change with another model (Gemini 4 Neon by default) in a loop until both agents agree. The model is named in one section of the skill. |
| `file-pr` | "file a PR" / "open an MR" | Files a short PR or MR that leads with the problem. Ends with `Created with <model> in <harness>.` |
| `babysit-pr` | "babysit" | Watches a PR or MR through CI and review, then the pipeline and k8s rollout after the merge. |
| `modernize` | "modernize" | Rebases an old PR, MR, or branch and decides if it should still exist. Knows FAIR's legacy-repo drift. |
| `leaving-pr-comments` | (automatic) | Every comment an agent posts for me names the model and harness. |
| `reflect` | "reflect" | Turns what a session learned into edits to the skill or `AGENTS.md` that should have known it, from any repo's thread. Proposes the list, then files the PR. |
| `mistake-proof` | "mistake-proof" | Makes a repeated agent mistake impossible in a repo: architecture first, then types, a lint, a test, and an instruction last. Proves each check fails on a real past mistake. |

### Project workflow

For large projects, mostly FAIR 2.0, sessions are disposable and state lives
where it belongs:

| What | Where |
|---|---|
| Work items | Forge issues, with plain labels (`idea`, `draft`, `ready`, ...) |
| Decisions | ADRs in the repo, `docs/adr/` |
| Thinking | RFC notes, in the repo or a team docs repo |
| In progress, in review | Derived from `item/<n>-*` branches and `Closes #<n>` MRs, never labels |

Labels, issue format, layout lines, and forge commands are in `spec`. Plain
labels only, so it works on GitLab Free.

| Skill | Say | What it does |
|---|---|---|
| `backlog-setup` | "set up the backlog" | Creates the labels and the triage log, moves a Markdown backlog into issues. |
| `rfc` | "idea: ..." / "rfc" | Captures an idea as an `idea` issue, or thinks it through in an RFC that ends in ADRs and issues. |
| `spec` | "spec <thing>" | Writes work-item issues a fresh agent can implement with no chat history. Extracts legacy behavior for replacements. |
| `triage` | "triage" | Checks issues against MRs, fixes labels, flags drift, picks the next batch with no file overlap, lists RFCs waiting for a decision. Logs to the triage log issue. |
| `meta-thread` | "meta thread" | Makes this thread the pinned place to discuss and dispatch a repo's work. Checks every fact against the forge and T3 before stating it, never from session memory. Reset it with `handoff` every couple of days. |
| `dispatch` | "dispatch 31 34" | Starts each issue in its own T3 Code thread and worktree, running `implement`. |
| `implement` | "implement #31" | Takes one issue to an MR with `Closes #31`, inside its spec, then runs `nihil-obstat`. |
| `review-pr` | "review !42" | Independent review against the issue, ADRs, and legacy parity, by a different model (the one `review-loop` names). In T3 Code it starts a reviewer thread. |
| `adr` | "adr" | Records or supersedes an architecture decision, with enforcement when possible. |
| `handoff` | "handoff" | Flushes unsaved decisions, debt, and open questions from a session into ADRs and issues. Its optional note stays on the machine, under `~/.local/state/agent-handoffs/`, never in the repo. |

The loop:

```
idea ─▶ rfc ─▶ adr + spec ─▶ I label ready ─▶ triage ─▶ dispatch ─▶ implement ×N
                                                ▲                   (nihil-obstat)
                                                │                        │
                                                └── I merge ◀── review-pr (other model)
handoff to flush unsaved decisions and debt
```

Dependencies between skills:

- `full-send` uses `review-loop`, `file-pr`, and `babysit-pr`.
- `nihil-obstat` uses `full-send`.
- `file-pr`, `babysit-pr`, and `modernize` use `leaving-pr-comments`.
- `implement` uses `nihil-obstat` (or `full-send`) and `adr`.
- `review-pr`, `triage`, `adr`, and `implement` use `leaving-pr-comments` for
  issue and MR comments.
- `rfc` uses `adr` and `spec` to conclude. `handoff` uses `adr`, `spec`, and
  `rfc`. `backlog-setup` uses `spec` and `triage`.
- `meta-thread` uses `triage`, `dispatch`, `rfc`, `spec`, `adr`, and
  `review-pr`, and resets with `handoff`.
- `reflect` uses `mistake-proof` and `file-pr`. `mistake-proof` uses
  `file-pr`.
- `adr`, `handoff`, `rfc`, and `backlog-setup` use `file-pr`. All workflow
  skills read the layout, labels, and issue format in `spec`.

## What changed from tstack

- **GitLab everywhere.** Every skill works with `glab` as well as `gh`. The
  forge comes from the remote host.
- **`babysit-pr` scripts:**
  - `pr-wait`: GitHub PR watcher, unchanged from tstack.
  - `mr-wait`: GitLab MR watcher with the same interface. It knows FAIR
    feature branches run no CI before the merge.
  - `deploy-wait`: runs after the merge on either forge. It waits for the
    merge commit's pipelines, finds the Helm release and namespace in the
    deploy job log, finds a kube context that can see it, and waits for
    `kubectl rollout status`. FAIR's deploy job doesn't use `helm --wait`, so
    this is the only real proof the deploy worked.
- **`full-send` owns the deploy.** It isn't done until the rollout is live. A
  broken deploy gets fixed forward or reverted. Merging to a production branch
  needs an explicit "to prod".
- **Attribution.** PR and MR descriptions end with
  `Created with <model> in <harness>.` and no harness trailer. Comments carry
  `🤖 <model> in <harness>, on behalf of <user>`. With that attribution,
  agents may comment and file PRs on repos I don't own.
- **`sol-loop` is `review-loop`.** The reviewer model is a setting, not the
  name: Gemini 4 Neon by default, then GPT Sol, then Claude. It works outside
  T3 Code through `agy -p`, `codex exec`, or `claude -p`.
- **`full-stop` is `nihil-obstat`.** "Full stop" read like an order to stop,
  and like ordinary emphasis. A Latin phrase never triggers by accident.
- Dropped: `council` and `takeover`.

## Ideas from pstack

Ported from Lauren Tan's [pstack](https://github.com/cursor/plugins/tree/main/pstack)
as ideas, not text. astack keeps its own shipping rules and its issue
workflow.

- **`reflect`** and **`mistake-proof`**, after pstack's `reflect` and
  `correct`. Here `reflect` files the PR itself, in the repo that owns the
  lesson.
- **Review findings need a repro.** In `review-loop` and `review-pr`, a blocker
  or should comes with a command and the wrong output it prints or should
  print. The author runs a repro the reviewer could not. A finding nobody
  could reproduce is a nit, except security, auth, and data-loss
  findings, which stay visible as unproven. After pstack's `interrogate`.
- **A patch-id check after a rebase,** as a note in `full-send`, to tell
  whether earlier proof and review still describe the code. After pstack's
  shipping playbook.

## Install

> [!WARNING]
> Don't run `./install.sh` verbatim unless you've replaced `global/AGENTS.md`
> and `shell/` with your own. It symlinks my personal global instructions
> (VPN, credential wrapper, forge handles) into `~/.claude/CLAUDE.md` and
> `~/.codex/AGENTS.md`.

```bash
./install.sh
```

This links each skill into `~/.agents/skills/` (Codex) and `~/.claude/skills/`
(Claude Code), along with the ERG/FAIR skills from
`~/dev/bts/fair/fair-skills` when that repo is checked out. It also links
[`global/AGENTS.md`](global/AGENTS.md), my instructions for every agent, to
`~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md`, and removes links to skills
that no longer exist. Edit skills here and the links pick up the changes.

### Agent shell

Agents write bash, but both used my zsh. Unquoted globs like
`--include=*.ts` failed there, often behind a pipe that still exited 0, so a
broken search could look like an empty one. Agents now get their own shell
setup in [`shell/`](shell/env.sh), and my zsh stays as it is.

`install.sh` links it to `~/.config/agent-shell`. Run that first, then set
this up once per machine. Agents read these settings when a session starts.
Use absolute paths; `~` may not expand.

Claude Code runs bash 5. In `~/.claude/settings.json`:

```json
"env": {
  "CLAUDE_CODE_SHELL": "/run/current-system/sw/bin/bash",
  "CLAUDE_ENV_FILE": "/Users/abzy/.config/agent-shell/env.sh"
}
```

Codex stays on zsh, with options that make it act like bash. In
`~/.codex/config.toml`:

```toml
[shell_environment_policy.set]
ZDOTDIR = "/Users/abzy/.config/agent-shell/codex"
```

To undo it, remove those three settings and start new sessions. Only the Mac
needs this; T3 Code on my Linux hosts already uses bash.

`handoff` keeps its notes outside every repo, in
`~/.local/state/agent-handoffs/`. Codex's workspace sandbox can't write there
until `~/.codex/config.toml` allows it:

```toml
[sandbox_workspace_write]
writable_roots = ["/Users/abzy/.local/state/agent-handoffs"]
```

Don't put secrets in `env.sh`: every agent command would get them. Pass a
secret only to the command that needs it. `scripts/test-agent-shell` checks
the setup, and `scripts/claude-usage` counts shell errors per week in Claude
Code.

To update everything, including third-party skills from `npx skills`:

```bash
./update.sh
```

Per-harness machine setup notes live in `docs/`:

- [Antigravity CLI (`agy`)](docs/gemini.md) — macOS + Nix sandbox and git/forge permissions.

## Requirements

- `gh` and `glab`, authenticated. ERG hosts need the ERG VPN (`ocvpn up egvpn`).
- `kubectl` with contexts that can read the deploy namespaces, for rollout
  checks.
- `python3` for the scripts.
- `review-loop` needs a reviewer model that didn't write the change:
  `delegate_task` in T3 Code, or the `agy`, `codex`, or `claude` CLI.
- `dispatch` needs T3 Code. `review-pr` and `triage` use it when it's there.

## License

[MIT](LICENSE). Original skills © Theo Browne. Some ideas come from pstack,
MIT, © Lauren Tan.
