# Style

Use ASD-STE100.

# Comments

Add comments ONLY for unclear or weird things. Don't tell what the code does, tell **why** it does it.
Comments should short.

# Committing

Write small, single-purpose commits.
One change per commit. Split distinct work into separate commits.

The style:

- Imperative mood, capitalized first word, no trailing period.
  e.g. `Add the reference source trait`, `Remove unused method`, `Use the new API`.
- When commiting formatting/linting fixes always use the message: `Fix formatting`.
- Use `Start implementing X` / `Start refactoring X` for the first commit of
  incremental work that doesn't work on it's own yet.
- Prefer these verbs: Add, Remove, Fix, Use, Implement, Refactor, Rename, Move,
  Split, Simplify, Deduplicate, Extract, Cache, Support, Convert, Propagate errors.
- Reference real symbols/fields/functions by name.
- do not write a message body, only one line message.

# Executing plans
- Implement plans in small steps, one logical change per step.
- "Plan this" means write the plan ONLY, Do not implement it.
- Do NOT commit the plan/docs.

# Staging & committing changes
- Stage ONLY the change in question. Never stage or commit debug prints,
  timers, profiling code, benchmarks, spec files, plans, or docs.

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
