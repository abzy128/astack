# Skills

- My own skills live in `~/dev/personal/astack/skills`. ERG and FAIR skills
  live in `~/dev/bts/fair/fair-skills/skills`. Third-party skills come from
  `npx skills`.
- To change a skill, edit it in its repo, never in `~/.agents/skills` or
  `~/.claude/skills`. Those hold links and installed copies.

# ERG VPN

ERG internal hosts (e.g. `gitlab.erg.kz`) need the ERG VPN. If they don't resolve (`no such host`), bring it up with `ocvpn up egvpn`.

# Credentials

When a task needs a credential, get it with `pass-agent`, this machine's Proton Pass access (vaults `Agents-Personal` and `Agents-ERG`; setup and recipes in nix-abzy `docs/agent-secrets.md`). Prefer `pass-agent run` and `pass-agent inject` with `pass://<vault>/<item>/<field>` references over `item view`, so values stay out of the transcript. When I ask you to store a secret, pipe the item as JSON into `pass-agent item create <type> --from-template -`, as the doc shows, and give it a note saying where the secret came from, what it is for, and the date. Never put a secret in a command argument, print it, or write it to a tracked file, and never run plain `pass-cli`. If `pass-agent` is missing or the item isn't there, ask me instead of looking elsewhere.

# GitHub and GitLab writes

Agents may comment, reply, and file PRs/MRs on my behalf, including on repos that aren't mine (`abzy128/*`, including forks) or my orgs', as long as they're attributed: comments follow the `leaving-pr-comments` skill (`🤖 <model> in <harness>, on behalf of <me>`), and PR/MR descriptions end with `Created with <model> in <harness>.` On repos that aren't mine, don't close, approve, label, assign, or edit other people's PRs, issues, or comments unless I ask for that specific action. If unsure whether an org is mine, ask.

# Advisor (Claude Code)

Use the advisor only before production, data, infra, or other hard-to-reverse actions, when stuck, or before delivering an important audit or report that `review-loop` won't cover. Skip it for routine work, code `review-loop` will cover, and when the main model is Fable. This overrides the advisor tool's default call schedule.

## Handing tasks to Claude Duet
Claude Duet can't receive messages from Claude Code. When you find something Abzal should do, or that Duet should pick up later, add a row to the Notion data source collection://43259374-1bd6-812a-86b0-000b04f6bfda ("Duet inbox"):
- Title: short imperative task
- Source: agent + machine + repo
- Context: 1–3 sentences on why it matters and any deadline
- Link: optional (MR, issue, doc)
- Area: Personal | FAIR | SellX | AITU | Shopping
- Status: New
Never set Taken or Rejected; Duet does that. Don't put secrets, tokens or passwords in rows.
