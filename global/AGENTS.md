# Skills

- My own skills live in `~/dev/personal/astack/skills`. ERG and FAIR skills
  live in `~/dev/bts/fair/fair-skills/skills`. Third-party skills come from
  `npx skills`.
- To change a skill, edit it in its repo, never in `~/.agents/skills` or
  `~/.claude/skills`. Those hold links and installed copies.

# ERG VPN

ERG internal hosts (e.g. `gitlab.erg.kz`) need the ERG VPN. If they don't resolve (`no such host`), bring it up with `ocvpn up egvpn`.

# GitHub and GitLab writes

Agents may comment, reply, and file PRs/MRs on my behalf, including on repos that aren't mine (`abzy128/*`, including forks) or my orgs', as long as they're attributed: comments follow the `leaving-pr-comments` skill (`🤖 <model> in <harness>, on behalf of <me>`), and PR/MR descriptions end with `Created with <model> in <harness>.` On repos that aren't mine, don't close, approve, label, assign, or edit other people's PRs, issues, or comments unless I ask for that specific action. If unsure whether an org is mine, ask.

# Advisor (Claude Code)

Use the advisor only before production, data, infra, or other hard-to-reverse actions, when stuck, or before delivering an important audit or report that Sol won't review. Skip it for routine work, code Sol will review, and when the main model is Fable. This overrides the advisor tool's default call schedule.
