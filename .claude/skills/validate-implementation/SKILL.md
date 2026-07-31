---
name: validate-implementation
description: 'Ruby / Rails agent self-check run BEFORE handing work back / before a human opens a PR. Runs rubocop, the specs for the modules the change touched, an acceptance cross-check against the ticket''s ACs, an ABDI architecture check, a secret / dependency scan, and an artifact drift-check, then iterates until green. Use when asked to "finish", "wrap up", "verify before PR", "run validate-implementation", "is this done", or at the end of any Ruby / Rails implementation task.'
version: 2.0.0
updated: 2026-07-28
---

# Validate Implementation — Ruby / Rails

The **agent-level** gate in the three-layer model (AC9):

> **validate-implementation self-check (this skill) → CI gate → human phase-exit approval**

Each layer is distinct and non-substitutable. This is the first and the only one the agent owns.
It never opens a PR, accesses a server, or deploys — those are hard limits (§E). It prepares a
clean diff on the local/feature branch.

> **Owned by the Ruby competence lead.** Tune the commands and checks below as the stack and
> conventions evolve — this file is meant to be edited gradually.

## Inputs

1. The **ticket** being implemented (Jira key + its Acceptance Criteria). If the ACs are not in
   context, fetch them first — the acceptance cross-check depends on them.
2. The command set below. A repo MAY override any command via a `## Build & test` section in its
   `AGENTS.md`; if that section is present, those commands win.

## The six checks (run in this order)

Run every check. Do **not** stop at the first failure — collect all failures, then fix and re-run.

1. **Lint / format** — `bundle exec rubocop`. Zero offenses.
2. **Tests** — run only the specs for the **modules your change touched**, not the whole suite by
   default (e.g. `bundle exec rspec spec/business/orders/`). Run the full suite only when the
   change is broad, crosses domains, or you are unsure of the blast radius. Selected specs green;
   never delete or skip specs to pass.
3. **Acceptance cross-check** — diff the implementation against **each** AC on the ticket. For every
   AC state: satisfied / not satisfied / out-of-scope, with the file(s) that satisfy it. Any
   unsatisfied in-scope AC blocks completion.
4. **Architecture conformance** — run the `abdi` skill **Mode 1** (review for violations) against
   the diff. No ABDI layer violations.
5. **Secret-scan** — scan the diff for secrets/credentials the `.aiignore` baseline lists
   (`config/credentials*`, `config/master.key`, `*.key`, `.env`). Nothing sensitive added.

6. **Artifact drift** — run the `drift-check` skill over the artifacts this change **consumed or
   updated** (DFA, `tokens.json`, schemas, diagrams, the ticket's ACs). A MAJOR-severity stale input
   blocks; for MINOR/PATCH, judge and say what you concluded. The Impact summary is authored *after*
   this check passes, so it is out of scope here — `drift-check` is re-run on it once it exists.

## Iterate until green

```
loop:
  run the checks, capturing output
  if all pass:            report PASS summary, stop
  if any fail:            READ the output, fix the cause (not the symptom), re-run
  if a check cannot run:  report which and why — never mark it PASS
```

Do not report "done" until every check is green or explicitly out-of-scope with a reason.

## Command set

| Check | Command | Pass condition |
|---|---|---|
| **Lint / format** | `bundle exec rubocop` | zero offenses (`rubocop -A` to autocorrect, then re-run) |
| **Tests (affected only)** | `bundle exec rspec <paths for the changed modules>` | selected specs pass; full suite only for broad changes; no `pending`/`skip` added to go green |
| **Acceptance cross-check** | manual diff vs the ticket's ACs | every in-scope AC satisfied, with the file that satisfies it |
| **Architecture conformance** | `abdi` skill **Mode 1** on the diff | no ABDI layer violations |
| **Dependency / secret audit** | `bundle exec bundle audit check --update` | no known CVEs in the bundle |
| **Artifact drift** | the `drift-check` skill | no MAJOR `STALE INPUT` on artifacts this change consumed or updated |

Notes: scope the arch-check and secret-scan to the diff. If `bundle audit` is missing, add
`gem "bundler-audit"` to the `:development` group rather than skipping it. Do not weaken RuboCop
config to pass — fix the cause.

## Output

- Per-check: `PASS` / `FAIL` / `SKIPPED (reason)`.
- Acceptance cross-check: one line per AC → satisfied / not / out-of-scope + evidence file.
- Green: `VALIDATE-IMPLEMENTATION: PASS — ready for human review`.
- Blocked: the exact failing checks and what remains. Never open a PR yourself.
