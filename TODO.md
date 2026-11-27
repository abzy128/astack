# TODO

Loose ends that aren't skills yet. Findings behind them are in `docs/usage/`.

- [ ] **Run eval judges as model calls, not agent sessions.** The fair-core
  memory eval started 1,065 full Opus sessions (tools, transcripts, T3
  threads) on 2026-11-22. A judge only reads a rubric and one item: call the
  API directly, or `claude -p` with no session persistence and a cheaper
  model, and batch items. Capture the pattern where future evals will find
  it (a skill, or fair-core's eval docs).
- [ ] **Decide whether `handoff` should exist.** Compaction with a warm cache
  keeps long meta threads going with better DevEx, and the handoff flow
  feels heavy. Its real job is moving decisions, debt, and open questions
  into ADRs and issues so other threads and dispatched agents see them, not
  saving context. Options: drop it; shrink it to "persist decisions and
  debt" run at milestones; or fold it into `reflect` or `triage`. Check
  whether anything in those three gets lost in practice before choosing.
- [ ] **Recheck `t3_thread_wait` on T3 Code 0.1.12 / 0.1.13.** Every call in
  Nov 21 to 26 came back `timedOut: true`, even with `status: completed`.
  After the servers and desktop run 0.1.13 for a few days, run
  `scripts/claude-usage --since <upgrade date>` and look at the wait-tools
  table. Still broken: report upstream to T3 Code with a sample result.
- [ ] **Stop shell polling in skills.** About 170 `sleep`/`until` calls in a
  month. Check `full-send`, `nihil-obstat`, `babysit-pr`, and `dispatch` for
  wording that leads agents to poll, and point them at `t3_background_wait`
  and PR watches. Also: read a finished task's output instead of waiting on
  it again.
