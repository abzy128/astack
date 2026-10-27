# astack

My everyday agent skills for Claude Code and Codex. They're adapted from
Theo's [tstack](https://github.com/t3dotgg/tstack) for how I work: personal
projects on GitHub, and ERG/FAIR work on GitLab (`gitlab.erg.kz`), where
merging deploys to Kubernetes.

## Skills

| Skill | Say | What it does |
|---|---|---|
| `full-send` | "full send" | Takes a change all the way to a merged PR or MR with a verified deploy, with nobody watching. |
| `full-stop` | "full stop" | Same as `full-send`, but stops when the PR or MR is ready for me to merge. |
| `sol-loop` | "sol loop" | Reviews a change with GPT Sol in a loop until both agents agree. |
| `file-pr` | "file a PR" / "open an MR" | Files a short PR or MR that leads with the problem. Ends with `Created with <model> in <harness>.` |
| `babysit-pr` | "babysit" | Watches a PR or MR through CI and review, then the pipeline and k8s rollout after the merge. |
| `modernize` | "modernize" | Rebases an old PR, MR, or branch and decides if it should still exist. Knows FAIR's legacy-repo drift. |
| `leaving-pr-comments` | (automatic) | Every comment an agent posts for me names the model and harness. |

Dependencies between skills:

- `full-send` uses `sol-loop`, `file-pr`, and `babysit-pr`.
- `full-stop` uses `full-send`.
- `file-pr`, `babysit-pr`, and `modernize` use `leaving-pr-comments`.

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
- **`sol-loop`** works from plain Claude Code through `codex exec`.
- Dropped: `council` and `takeover`.

## Install

```bash
./install.sh
```

This links each skill into `~/.agents/skills/` (Codex) and `~/.claude/skills/`
(Claude Code), the same way my other skills are linked. Edit skills here and
the links pick up the changes.

## Requirements

- `gh` and `glab`, authenticated. ERG hosts need the ERG VPN (`ocvpn up egvpn`).
- `kubectl` with contexts that can read the deploy namespaces, for rollout
  checks.
- `python3` for the scripts.
- `sol-loop` needs GPT Sol: `delegate_task` in T3 Code, native in Codex, or
  the `codex` CLI from Claude Code.

## License

[MIT](LICENSE). Original skills © Theo Browne.
