---
name: implement
description: 'Work a Jira ticket end to end for Backend, Frontend or Mobile. Resolves the ticket''s full context and linked artifacts before any code is written — including every comment on the ticket and its parent, paged to the end — flags whatever is missing, writes a versioned implementation checklist into the ticket''s directory under docs/tickets/, then implements test-first (Red-Green-Refactor) and verifies against the house rules. Use when asked to "implement PROJ-123", "work on this ticket", "start this task", "pick up ", or when handed a ticket key or link to build.'
tools: Read, Glob, Grep, Bash, Write, Edit, TodoWrite
version: 1.3.1
updated: 2026-07-28
---

# Implement a Ticket

Entry point for Backend, Frontend and Mobile work. **Context resolution is front-loaded**: no code until you know which artifacts the ticket has, which are missing, and what each says. Then work **test-first** against a checklist that lives in the repo.

> **Why.** Agents that start from the ticket title re-invent decisions already recorded in a DFA, a Figma design, or a `tokens.json`. Step 1 exists to stop that.

**Shape of a run:** resolve artifacts (1) → read house rules (2) → write the versioned checklist under `docs/tickets/` (3) → test baseline, then Red-Green-Refactor per AC (4) → `validate-implementation` until green (5) → Impact summary (6) → hand back (7).

> ⚠️ **This file will be split into two skills** — Backend, and Frontend / Mobile / client-side — once reviewed. Both tracks are kept here so they can be reviewed side by side. Every section is tagged **[SHARED]**, **[BACKEND]** or **[FRONTEND / MOBILE]** so the split is mechanical: keep the shared sections in both files, drop the other track's.

## Jira is the single source of truth (AC2)

Every input is resolved **from the ticket**. Never hunt for a plausible substitute, never infer a requirement no artifact states.

- **No ticket URL or key?** Ask before anything else. Do not start from a prose description — the ticket is what the ACs, links and attachments hang off.
- **A needed artifact missing or unreachable?** **Ask the developer for its path or URL.** Name it, say what you need it for, wait. Do not guess, and do not substitute a file that merely looks related.

## Hard limits (§E — non-negotiable) **[SHARED]**

Agentic **inside** a phase; stop at its boundary.

- **Never open a pull request.** Prepare the diff on a local/feature branch; a human opens and owns the PR.
- **Never access a server or deploy.** Deploy targets in `AGENTS.md` are read-only context.
- **Phase exit is a human gate.** Finishing this skill means "ready for review", not "done".
- **Never report work complete without a green `validate-implementation`** (Step 5). Believing the work is finished triggers verification; it does not replace it.

---

## Step 1 — Resolve the ticket and its artifacts **[SHARED]**

### 1a. Fetch the ticket with *all* its attributes

Use the **Atlassian MCP**, and read **every** attribute — any of them can carry a link:

- description and the **AC field**;
- **remote links** (DFA / Impact Summary / Test Plan live here, by title);
- **attachments**;
- **custom fields**, including the Figma/design field;
- **every comment, read in full** — see 1a-i;
- labels, components, fix version, linked issues.

Collect every URL. A link buried in a comment is still a link.

### 1a-i. Read **every** comment, oldest to newest

**Comments are required reading, not a place to skim for links.** The AC amendment, the scope cut, the rejected approach and the undocumented edge case routinely live there. Reading the description and skipping the thread is the most common way an agent builds the wrong thing from a correct ticket.

1. **Page through to the end.** Jira paginates comments — the payload gives a page plus a `total`. **Compare what you received against `total` and fetch until they match.** The decisive comment is usually the newest, which is exactly the one a single unpaginated fetch drops.
2. **Read the whole comment, not its first line.** Long comments bury the qualifier ("…but only for admins", "…we're not doing the export in this ticket") at the bottom.
3. **Open what they carry.** Comment attachments and inline images are content: expected-UI screenshots, error dumps, payload samples, schema snippets.
4. **Read the parent's and relevant siblings' comments too** (1b) — epic-level decisions are argued one level up, not on your subtask.

| In a comment | What it means for you |
|---|---|
| An AC restated, narrowed or added | The AC field may be stale — see the conflict rule below |
| Scope explicitly cut ("not in this ticket") | Do not build it; say in your report that a comment excluded it |
| An edge case, error shape or validation rule | A test case, usually one the ACs do not name |
| An approach considered and rejected | Do not re-propose it — that re-litigates a settled decision |
| A link, path, key, env var, endpoint or ID | Collect it like any other artifact link |
| A question left unanswered | An open gap for your report — not something you may answer yourself |

**When a comment conflicts with the description or ACs, do not pick a winner silently.** The newest comment is usually current intent and the AC field usually the stale one — but the ACs are what `validate-implementation` cross-checks and what you quote verbatim into the checklist, so an undocumented divergence means the acceptance check verifies the wrong thing. **Say so, quote both, and ask the BA to update the AC field** before building to the comment. Same rule as "an ambiguous or missing AC always goes back to the BA" (Step 3), applied where a comment is what made the AC ambiguous.

**Record it in the resolution table**: how many comments you read, and every material decision taken from them. "Read 14 comments" is not the point — "comment 2026-07-22 cut CSV export from scope" is.

### 1b. Walk the hierarchy — parent and siblings

Fetch the **parent** (story/epic) and the **siblings** under it. Context and artifacts are frequently attached one level up or to a neighbouring subtask:

- the parent usually holds the functional spec, epic-level scope, and the design;
- siblings show the rest of the scope — the API another subtask adds, the component someone already built, the migration that lands first;
- a sibling's DFA may already cover your change;
- **their comments count too** — apply 1a-i to the parent and to any sibling whose scope touches yours. An epic-level decision recorded only in the epic's thread still binds your subtask.

Note anything from a sibling your work must not contradict or duplicate.

### 1c. Search the repo docs by Jira code **[BACKEND]**

Before assuming no DFA exists, **search** `docs/` **by ticket key, parent key and epic/milestone key**:

- `docs/<EPIC-OR-MILESTONE-KEY>/` — where `zero-sprint` and `dfa-generator` write, e.g. `docs/BBEE-27/001_dfa_orders.md`;
- `docs/dfa/<KEY>/` — DFAs with no epic context;
- `docs/zero_sprint/` — project-level aggregates from `zero-sprint`;
- any `.dbml` schema or `.puml` C4 diagram under `docs/` for the same key.

Grep the bare key too (`grep -r "BBEE-27" docs/`) — a DFA covering your ticket may be filed under a sibling's name. **Zero Sprint output is the highest-value context there is**, and easy to miss because it is filed by milestone rather than by ticket.

### 1d. Resolve the artifact set

Per the artifact registry (`instructions/artifacts.md`):

| Input | Where it lives | Needed by |
| --- | --- | --- |
| **Acceptance criteria** | the ticket's AC field | everyone — the acceptance cross-check depends on them |
| **User story / description** | the ticket | everyone |
| **Functional spec** | Confluence, via a ticket remote link | everyone, when the change is non-trivial |
| **Glossary / scope** | Confluence, via a ticket remote link | everyone, when domain terms are involved |
| **DFA** — API contract + Impact summary (§9) | `docs/…` per 1c, remote link "DFA" | **[BACKEND]** authors it · **[FRONTEND / MOBILE]** consume the contract **and the Impact summary** |
| **Zero Sprint docs** | `docs/<milestone>/`, `docs/zero_sprint/` | **[BACKEND]** — scope, schema, C4 |
| **UI design** | the ticket's Figma field | **[FRONTEND / MOBILE] only — Backend never consumes the design** |
| `tokens.json` | the frontend/mobile repo | **[FRONTEND / MOBILE]** |
| **design-spec** ⏸ | repo, linked on the ticket | **[FRONTEND / MOBILE]** — on hold; do not block on it |
| **Related repos** | the repo-root `AGENTS.md` `## Routing` block | anyone touching more than one repo |

Then **report a resolution table** before doing anything else:

```
TICKET: PROJ-123 — <summary>
  parent ............... PROJ-100 (epic) — <summary>
  siblings ............. PROJ-121, PROJ-122 (2 relevant: shared Orders API)
  ACs .................. FOUND (4 criteria)
  comments ............. READ 14/14 on PROJ-123, 6/6 on PROJ-100
                         → 2026-07-22: CSV export cut from scope
                         → 2026-07-25: AC3 narrowed to admins only (AC field not updated — asking BA)
  Functional spec ...... FOUND — <confluence url> (on the parent)
  DFA .................. FOUND — docs/PROJ-100/001_dfa_orders.md@2.1.0
  Zero Sprint .......... FOUND — docs/PROJ-100/ (scope, schema, C4)@1.2.0
  Design (Figma) ....... MISSING → asking developer
  tokens.json .......... FOUND — tokens.json@1.4.0
  design-spec .......... ON HOLD (not expected)
  drift ................ 1 STALE INPUT — DFA pinned to tokens.json@1.2.0 (now 1.4.0)
```

### 1e. Check the resolved set for drift **[SHARED]**

Run **`drift-check`** over the artifacts you just resolved — **now, before planning.** Drift found here is cheap; found after implementation it means you built against a contract that had already moved, and you rewrite the work. This is where it is actionable: a DFA pinned to a superseded `tokens.json`, or an Impact summary derived from a re-cut DFA, tells you the artifact you are about to trust describes an older reality.

| Verdict | What to do |
|---|---|
| **STALE INPUT**, MAJOR, on something you will build against | **Stop.** Re-derive before planning — by its owner, or by you if it is this phase's own artifact. Building on it knowingly is the mistake. |
| **STALE INPUT**, MINOR / PATCH | Note it, say what you concluded, proceed. |
| **BROKEN LINEAGE** | Treat as a missing artifact — ask the developer (see the gate below). |
| **UNTRACEABLE** | Expected while the `inputs:` convention is being adopted. Report the count; not a defect each. |

Record the result on the `drift` line of the resolution table.

### Gate on what is missing

- **A required input is missing** → **stop and ask the developer for its path or URL.** Name the artifact, say who owns it (per the registry), wait. Do not guess an API shape, colour, spacing value, or business rule an absent artifact was supposed to define.
- **No ACs at all** → stop. Without ACs there is nothing to verify against and `validate-implementation` cannot run its acceptance cross-check.
- **The artifact *this* phase produces is missing** → produce it first: **[BACKEND]** no DFA after searching per 1c → run `dfa-generator`, get it reviewed, continue. Broad or unclear epic scope → `zero-sprint` is the pre-development path, not this skill.
- **An optional artifact is missing** and the work is genuinely unblocked → proceed, and list the gap in your final report so the human gate sees it.

Never write `TODO` in place of a business decision. A missing decision is a question for a human, not a placeholder in the code.

## Step 2 — Read the house rules for this repo **[SHARED]**

1. The repo-root `AGENTS.md` — project domain, routing, `## Build & test`, `## Boundaries`, `## DoD / quality bar`.
2. The synced technology rules and **every** file in the instructions directory (the tech `AGENTS.md` tells you how to discover them). Not optional reading — they are the definition of "correct" for this codebase.

## Step 3 — Write the implementation checklist **[SHARED]**

Before editing code, write the checklist that carries the work. It is a **real file committed to the repo**, not a chat message: it records what you loaded, what you intend to do, and **you tick its boxes as you go** — so anyone picking the ticket up mid-flight sees where it stopped and what it was built from.

### Where it goes — `docs/tickets/`, mirroring the Jira hierarchy

**Every checklist lives under `docs/tickets/`** — one home, so a reviewer or the next agent has exactly one place to look. Within it, the checklist sits in the ticket's own directory, nested to match the ticket tree:

| Situation | Path |
|---|---|
| The parent's directory already exists under `docs/tickets/` | `docs/tickets/<PARENT-KEY>/<TICKET-KEY>/implementation_checklist.md` |
| No parent directory there | `docs/tickets/<TICKET-KEY>/implementation_checklist.md` |

So subtask `PROJ-123` under epic `PROJ-100`, where `docs/tickets/PROJ-100/` exists, becomes `docs/tickets/PROJ-100/PROJ-123/implementation_checklist.md`.

- **Create `docs/tickets/` if absent** — it is the correct location even for the repo's first checklist. Never fall back to the top of `docs/`.
- **Check for the parent directory before creating anything** — `ls docs/tickets/` and look for the parent, grandparent and epic keys from 1b. A flat `docs/tickets/PROJ-123/` next to an existing `docs/tickets/PROJ-100/` breaks the mirror and the next agent will not find it. With several ancestors, nest under the **nearest**.
- `docs/tickets/` is for checklists only — **not** for the DFAs and Zero Sprint output from 1c. Those stay at `docs/<EPIC-OR-MILESTONE-KEY>/`; never move them there, never look for them there.
- Never invent a hierarchy Jira does not have: nest only under a genuine ancestor key, and never rename or move an existing ticket directory to make room.

### What it contains

**1. Frontmatter.** The default artifact rule applies (`instructions/artifacts-versioning.md`) — the checklist is versioned like any artifact, and **every artifact resolved in Step 1 is recorded as an input with its version.** That is what makes it drift-checkable and what tells a reviewer which revision of the ACs the work was built against:

```yaml
---
title: PROJ-123 — implementation checklist
version: 1.0.0
updated: <today>
ticket: PROJ-123
parent: PROJ-100
inputs:
  - PROJ-123 (Jira ACs)@<ticket Updated timestamp, UTC>
  - docs/PROJ-100/001_dfa_orders.md@2.1.0
  - <confluence functional spec url>@<page version>
  - tokens.json@1.4.0
---
```

Record a version for **every** input. Where an artifact carries none of its own, use its tool-native revision (Jira/Confluence/Figma history) per `artifacts-versioning.md`; if there is genuinely nothing to cite, write `@untracked` rather than leaving it blank — a missing version is a fact, not a formatting gap.

**2. Context loaded** — the 1d resolution table, including MISSING and ON HOLD rows and the drift verdict. What you did *not* have is as load-bearing as what you did: it records which gaps the human gate must judge.

**3. Decisions taken from comments** — every material decision from the threads per 1a-i, dated and attributed to its ticket. This is the only place a reviewer can see that a scope cut or narrowed AC came from the discussion rather than from you: the thread is not in the repo, and nobody re-reads 14 comments at the gate. Include any comment/AC conflict you raised with the BA and what you built meanwhile. Omit the section only if there were no comments at all.

**4. Acceptance criteria** — one checkbox per AC, **quoted verbatim**. Not paraphrased: the Step 5 acceptance cross-check compares the implementation against these exact words.

**5. Steps** — the plan as checkboxes in execution order, each naming the file it touches, the layer it belongs in (per the tech's architecture rules) and the AC it serves. It starts with the 4a test baseline, because that is genuinely first.

### Shape

````markdown
## Context loaded

| Artifact | Status | Version |
|---|---|---|
| Acceptance criteria | FOUND (4 criteria) | PROJ-123@2026-07-26T11:04Z |
| Comments | READ 14/14 + 6/6 on parent — 2 decisions taken (below) | — |
| DFA | FOUND | docs/PROJ-100/001_dfa_orders.md@2.1.0 |
| Functional spec | FOUND (on parent) | <url>@rev-14 |
| Design (Figma) | MISSING — asked developer 2026-07-28 | — |
| design-spec | ON HOLD — not expected | — |
| Drift | 1 STALE INPUT (MINOR) — noted, proceeding | — |

## Decisions taken from comments

- 2026-07-22 (PROJ-123) — CSV export cut from this ticket's scope; not built
- 2026-07-25 (PROJ-100) — AC3 narrowed to admin users only; **AC field still says all users** — asked BA
  to update, building to the AC as written until they confirm

## Acceptance criteria

- [ ] AC1 — "<quoted verbatim from the ticket>"
- [ ] AC2 — "<quoted verbatim from the ticket>"

## Steps

- [ ] **Test baseline** — locate tests covering orders creation; run and record the count
- [ ] **Red** — failing spec for the AC1 discount rule → `spec/business/orders/apply_discount_spec.rb`
- [ ] **Green** — `business/orders/apply_discount.rb` (Business layer) — AC1
- [ ] **Refactor** — extract the rate table, re-run
- [ ] **Red** — failing request spec for the AC2 error shape
- [ ] **Green** — `app/controllers/api/orders_controller.rb` (App layer) — AC2
- [ ] `validate-implementation` green
- [ ] Impact summary into DFA §9, DFA version bumped
- [ ] Hand-back: artifact links listed for the developer
````

### Ticking it

- **Tick as you finish each step, not in one batch at the end.** A checklist filled in at hand-back is a summary, and worth nothing if the run is interrupted.
- **A box is ticked only when its own verification passed** — the test is green, not the code is written.
- **When reality diverges from the plan, edit the checklist and say why** under the step. Discovering that AC2 needs an unscoped migration is exactly what the human gate needs to see; silently doing it and ticking the original box hides it.
- **Bump the checklist's `version`** whenever you change its steps or ACs mid-run, per the default rule.
- Use `TodoWrite` alongside it: the file is the durable record, `TodoWrite` the in-session view. If they disagree, the file is wrong.

If the plan reveals the DFA or design is wrong or unimplementable, **stop and say so**. Feasibility problems go back to the artifact's owner, not around them silently — Design, Backend and Frontend iterate for exactly this reason (see the conflict-resolution table in `instructions/workflow.md`). An ambiguous or missing AC always goes back to the BA; never resolve one yourself.

## Step 4 — Implement, test-first **[SHARED]**

### 4a. Establish the test baseline — before touching production code

**First find out what the existing tests say.** Not writing code, not re-reading the DFA — running whatever already covers the area you are about to change.

1. **Search for tests covering the target feature.** `instructions/test.md` says where this tech keeps them; then grep by domain noun, class/component name, endpoint path, and Jira key.
2. **If tests exist — run them now and record the result.**
   - **They pass** → that is your baseline. Every failure after this point is yours, which is the entire reason for running them first.
   - **They fail before you changed anything** → **stop and report it.** A pre-existing failure is not yours to absorb into this diff: it buries a real problem in unrelated work and destroys the baseline separating your breakage from theirs. Name the failing tests and ask whether to fix them as separate work or proceed with a recorded red baseline.
   - **They cannot run at all** (missing fixtures, broken harness, no database) → report that too. Never proceed as though an unrunnable suite were green.
3. **If no tests cover the feature** → you are writing the first one, and it must fail first. Go to 4b.

Record the outcome on the **Test baseline** step **with the numbers**: `12 examples, 0 failures` is evidence; "tests pass" is not.

### 4b. Red → Green → Refactor

Work **AC by AC**, one cycle at a time within each:

| Phase | What it means | Done when |
|---|---|---|
| **Red** | Write the test that expresses the AC, then **run it and watch it fail**. | It fails **for the reason you intended** — read the message. A test failing on a typo, missing import or wrong path has proved nothing about the behaviour. |
| **Green** | Write the smallest production change that makes it pass. | The new test passes **and** the 4a baseline is still green. |
| **Refactor** | Clean up to the house patterns — the tech's architecture rules and its skills below. | Tests still pass; no behaviour added. |

- **Never write production code that no failing test points at.** A test written after the code it covers only proves the code does what it does.
- **Never weaken a test to reach Green.** No loosened assertion, widened matcher, added skip, or deleted case. A test that blocks you is either right — fix the code — or genuinely wrong, in which case say so explicitly and get it agreed before touching it. This is the exact failure mode `instructions/ai-review-checklist.md` §4 exists to catch, and a reviewer will be looking for it.
- **Tick the checklist per cycle**, not per AC.
- **Run the focused test every cycle and the scoped suite at each AC boundary.** `validate-implementation` runs everything at the end; do not let that be the first full run.

### 4c. Use the technology's own skills

Do not improvise what a skill already encodes — they carry the house patterns.

**[BACKEND]**

| Stack | Reach for |
| --- | --- |
| Ruby / Rails | `abdi` (scaffold Operation/Form/Action), `search-service`, `instructions/libraries.md` |
| Python | `instructions/libraries.md`, the reviewer's rules |
| Node.js | `cloudwatch-logging`, `image-processing`, `pdf-generation`, `instructions/libraries.md` |

Implement against the DFA's API contract. If you must deviate, update the DFA and bump its version — the contract is what Frontend is building against, so a silent deviation breaks them.

**[FRONTEND / MOBILE]**

| Stack | Reach for |
| --- | --- |
| React | `react-best-practices`, `nextjs-best-practices`, `composition-patterns` |
| React Native | the RN rules in `AGENTS.md` |

Consume `tokens.json` rather than hardcoding values, and build against the DFA's API contract. A hardcoded hex that should have been a token is a defect, not a shortcut.

## Step 5 — Run `validate-implementation` (mandatory) **[SHARED]**

**The moment you believe the work is done, run the technology's `validate-implementation` skill.** That belief is not a conclusion you may report — it is the trigger for verification. There is no path from "I think this is finished" to handing back that skips this step, and a task is never complete because the code looks right.

Iterate until green: read the output, fix the cause, re-run. `validate-implementation` is the agent layer of the three-layer model (agent self-check → CI gate → human phase-exit approval), and it owns the **acceptance cross-check** against the Step 1 ACs.

It also re-runs the **artifact drift-check**. Step 1e stops you building on a stale artifact; this second pass catches inputs that moved **while** you worked — routine, because Design, Backend and Frontend iterate on the same scope in parallel.

If a check cannot run, report which and why — never mark it PASS. Do not report the task complete while any check fails. Tick the checklist's `validate-implementation` box only once it is actually green.

## Step 6 — Write the Impact summary — **only after** `validate-implementation` **is green**

**Do not write it earlier.** It states which modules *actually* changed, and that set is not final until verification passes: fixes made while iterating in Step 5 add, remove and move modules. An Impact summary written against the pre-verification diff describes code that no longer exists — and QA scopes regression from it.

### **[BACKEND]** — into the DFA, not a separate file

The backend Impact summary is **§9 of the DFA** (`dfa_template.md`). Fill in its table — one row per impacted module: **module · change · Jira ticket** — and bump the DFA's version. No standalone document. Include modules you only *touch*, not just those you own.

Resolve every Jira key via the **Atlassian MCP**; never type keys from memory. A change mapping to no ticket is a gap — raise it rather than inventing a key.

Frontend and QA both read this table, so name modules exactly — "various services updated" is unusable.

### **[FRONTEND / MOBILE]** — the consolidated Impact Summary

Produce the standalone document **QA receives as the single artifact for the whole change**. It digests (1) the backend Impact summary from the DFA §9 and (2) the modules Frontend / Mobile actually changed.

Consolidate, don't concatenate: **one table** in the same shape as DFA §9 — module · change · Jira ticket — covering both sides. Where the backend's stated impact turned out wrong or incomplete once you integrated against it, correct the row and say so explicitly; QA relies on this being current, not on matching what was planned.

Frontmatter per `instructions/artifacts-versioning.md`, with `upstream:` set to the DFA:

```yaml
---
version: 1.0.0
updated: <today>
upstream: dfa/PROJ-123@2.1.0
inputs:
  - dfa/PROJ-123@2.1.0
  - PROJ-123 (Jira ACs)@<ticket Updated timestamp, UTC>
  - tokens.json@1.4.0
---
```

**[SHARED]** After writing it, re-run `drift-check` alone to confirm its recorded `inputs:` are current — this is the one artifact `validate-implementation` could not have checked, because it did not exist yet.

**[SHARED]** Then close out the checklist: tick its remaining boxes, and if any input moved while you worked, update that row in `inputs:` to the version you actually finished against and bump the checklist's own `version`. A checklist left mid-ticked reads as an abandoned run.

## Step 7 — Hand back, and get the artifacts linked to Jira **[SHARED]**

An artifact not linked on its ticket **is not delivered** (AC2), however complete it is in the repo. Close the loop before you stop.

**Ask the developer to link every artifact you produced or updated**, using the exact remote-link titles from `instructions/artifacts.md`. Spell out the list so it is a click, not a research task:

```
Please link these on PROJ-123 before moving it to review:
  • remote link "DFA"            → docs/PROJ-100/001_dfa_orders.md   (updated to 2.2.0)
  • remote link "Impact Summary" → docs/PROJ-123/impact_summary.md   (new, 1.0.0)
```

If Jira write access is authorized and the developer asks, add the links yourself — but **never add or change anything on a ticket unasked.** Report what you would link and let them decide.

Then report:

- The checklist path, and confirmation that every box is ticked or annotated.
- Per-AC status, with the file satisfying each.
- The 4a test baseline and the final test counts.
- The branch name and a summary of the diff.
- Where the Impact summary landed — DFA §9 (Backend) or the consolidated document (FE/Mobile).
- Every decision taken from a comment thread, and any comment/AC conflict still unresolved.
- Every Step 1 gap still open, and every assumption you made.
- `validate-implementation` result.
- The links the developer still needs to add.

End with `READY FOR HUMAN REVIEW` — then stop. Do not open a PR.

## Output contract

```
IMPLEMENT: PROJ-123
  Context ......... <n> artifacts resolved, <n> missing (listed)
                    parent <KEY>, <n> siblings reviewed
                    comments: <n>/<n> read (+<n>/<n> parent), <n> decisions taken (listed)
                    drift: IN SYNC | <n> stale (listed)
  Checklist ....... docs/tickets/PROJ-100/PROJ-123/implementation_checklist.md@1.1.0
                    <n>/<n> steps ticked
  Test baseline ... 12 examples, 0 failures (pre-existing) | NONE — first test written
  Tests ........... <n> added, <n> examples, 0 failures
  validation ....... PASS | FAIL (<failing checks>)
  Impact summary .. BE: <dfa path> §9  |  FE: <consolidated doc path>
  Branch .......... <branch>
  Open gaps ....... <list or none>
  To link on Jira . <list or none>
  → READY FOR HUMAN REVIEW
```

## Notes

- **QA is not in scope here.** QA drafts its plan from the ACs + the consolidated Impact Summary + the DFA; a separate phase behind a human gate.
- **BA and Design artifacts are inputs, never outputs of this skill** — see `instructions/artifacts.md` for who owns them.
- Step 1 is deliberately reusable. If a ticket-artifact resolver is later extracted into its own skill, call it rather than re-implementing resolution.
- **The checklist is a working artifact, not a phase deliverable.** It is not in the `instructions/artifacts.md` registry and QA does not consume it — the Impact Summary carries downstream. Its value is traceability during the run and at the human gate: which artifact versions the work was built from, and which steps actually completed. It stays in the repo after hand-back.
