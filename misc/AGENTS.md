# Comments

Add comments ONLY for unclear or weird things. Keep them short.

# Committing

Write small, single-purpose commits.
One change per commit. Split distinct work into separate commits.

The style:

- Imperative mood, capitalized first word, no trailing period.
  e.g. `Add the reference source trait`, `Remove unused method`, `Use the new API`.
- When committing formatting/linting fixes always use the message: `Fix formatting`.
- Use `Start implementing X` / `Start refactoring X` for the first commit of
  incremental work that doesn't work on its own yet.
- do not write a message body, only one line message.

# Executing plans
- "Plan this" means write the plan ONLY, Do not implement it.
- Do NOT commit the plan/docs.

# Staging & committing changes
- Stage ONLY the change in question. Never stage or commit plans or spec files.
- Leave docs uncommitted by default. Commit them when the user explicitly requests it.

# Reviewing branches/PRs
- Report only major / high-severity issues with real concerns. Skip nitpicks
  unless I ask for a thorough pass.

# Debugging
- Prefer fixing the root cause over adding a flag/patch. If a solution feels
  like a patch or introduces a code smell, say so and propose the root fix.
- When a run is slow or expensive (minutes/hours), front-load enough logging
  in a single pass - don't iterate one print at a time.

# Testing Philosophy
- Prefer end-to-end tests that exercise the full compiler + runtime flow over
  isolated unit tests. A true unit test needs a VERY good reason.
- Verify new tests FAIL before the change and PASS after - be skeptical that
  passes aren't vacuous and that expected failures make sense.
