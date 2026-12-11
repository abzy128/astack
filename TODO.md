# TODO

Loose ends that aren't skills yet. Findings behind them are in `docs/usage/`.

- [ ] **Run eval judges as model calls, not agent sessions.** The fair-core
  memory eval started 1,065 full Opus sessions (tools, transcripts, T3
  threads) on 2026-11-22. A judge only reads a rubric and one item: call the
  API directly, or `claude -p` with no session persistence and a cheaper
  model, and batch items. Capture the pattern where future evals will find
  it (a skill, or fair-core's eval docs).
- [x] **Decide whether `handoff` should exist.** Shrunk to flushing unsaved
  decisions, debt, and open questions into ADRs and issues, with the note and
  MR optional, and relaxed `meta-thread`'s reset gate so resets don't block on
  a handoff turn.
- [ ] **Recheck `t3_thread_wait` on T3 Code 0.1.12 / 0.1.13.** Every call in
  Nov 21 to 26 came back `timedOut: true`, even with `status: completed`.
  After the servers and desktop run 0.1.13 for a few days, run
  `scripts/claude-usage --since <upgrade date>` and look at the wait-tools
  table. Still broken: report upstream to T3 Code with a sample result.
  Dec 11: no `t3_thread_wait` calls since Nov 26, so still unknown.
- [x] **Stop shell polling in skills.** Tightened `babysit-pr` (clear
  `Monitor` vs `t3_background_wait` precedence, read finished tasks instead of
  waiting again, timer tool instead of `sleep` on rate limits), reinforced
  no-polling in `full-send`, and persisted `mr-wait`'s `NO_PIPELINE_GRACE`
  across restarts. Rechecked Dec 11: forge polling is nearly gone.
- [ ] **Wait on remote jobs in the background.** Since Dec 2, most `sleep`
  and `until` polls are fair-infra loops waiting on Spark jobs over `ssh`,
  46 of 63 in the foreground. Tell agents (fair-infra's `AGENTS.md`, or a
  knowledge skill) to run such a loop as a background command and wait with
  `t3_background_wait`. Waiting on finished tasks also still fails (15 of
  247 `t3_background_wait` calls). See `docs/usage/2026-12-11-claude-code.md`.
