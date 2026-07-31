---
applyTo: '*'
description: The COAX agentic development workflow (AC1) — the BA → Design → BE/FE → QA phase flow, what each phase consumes and produces, the human phase-exit gates, the pre-development Zero Sprint and detailed-DFA entry points, and the bounded-autonomy policy (§E) with its hard limits: no auto-PR, no server access, no deploy. Read this to know where you are in the process and where you must stop.
version: 1.1.0
updated: 2026-07-28
---

# The COAX Agentic Development Workflow (AC1)

How work moves from a client need to shipped code, and **where an agent must stop**. Companions: `artifacts.md` (who owns each artifact) · `artifacts-versioning.md` (how each is versioned).

## The policy in one line

> **Agentic *inside* a phase. Human-gated *between* phases.**

Deliberate and conservative, not a temporary limitation. Inside a phase, be as autonomous as the task allows. At the boundary, stop and hand to a named human.

---

## Hard limits (§E) — enforced, not advisory

An agent **MUST NOT**:

1. **Open a pull request automatically.** Prepare the branch and diff; a human opens and owns it.
2. **Access any server.** No SSH, no production console, no remote database.
3. **Deploy anything.** Deploy targets in `AGENTS.md` `## Routing` are read-only context.

Enforced at the system level — agent credentials carry no PR-write or deploy scope, and no server or production credentials exist in the agent environment. The rule here documents the enforcement; it is not the enforcement itself. **If you appear to have the ability to do one of these things, that is a misconfiguration — stop and report it.**

Inside a phase an agent **MAY** freely: read and resolve artifacts, analyze, draft artifacts and code on a local/feature branch, and run local and sandboxed checks.

> **CI carve-out.** The `ai_infrastructure` sync workflows *do* open PRs in target repos: CI distribution under a GitHub App, not an agent inside a phase, and the one documented exception to limit 1. It does not license an agent to open a PR.

---

## The phases

Every phase produces its own artifact and **exits through a human approval recorded on the ticket**.

```
                 ┌─────── iterate for consistency ───────┐
                 ▼                                       ▼
  BA ──▶ ┌── Design ───────── Backend ───── Frontend / Mobile ──┐──▶ QA ──▶ release
    │    └───────────────────────────────────────────────────────┘     │
    └──────────────── everything traces back to the ACs ───────────────┘
```

BA feeds all three middle phases; Design, Backend and Frontend then **iterate among themselves** (below) before the work reaches QA.

**1. BA** — *consumes* client brief, discovery · *produces* user stories, acceptance criteria, functional spec, glossary/scope · *exit gate* ACs are a plain, independently verifiable checklist on the ticket, with every artifact linked per `artifacts.md` · *tooling* not distributed from this hub.

**2. Design** — *consumes* ACs, and **optionally the DFA** when the technical design constrains the UI (what the API can return, what is expensive to compute, which states actually exist) · *produces* UI design, design system, `tokens.json`, Code Connect *(design-spec is ⏸ on hold — see `artifacts.md`)* · *exit gate* developer feasibility sign-off, confirming it is buildable before code starts · *tooling* not distributed from this hub.

**3. Backend** — *consumes* **everything from the BA phase**: ACs, user stories, functional spec, glossary/scope · *produces* DFA incl. API contract **and the Impact summary section**, implementation, ADRs, migrations · *exit gate* human review of the DFA before implementation, human-owned PR after it · *skills* `implement` (entry point), `dfa-generator`, `c4-architecture-diagrams`, the tech's scaffolds, `validate-implementation`.

> **Backend never consumes the design. Never.** Backend works from the BA artifacts alone. A UI mockup is not a requirement: building the API around a screen layout couples the contract to a visual decision that will change, and substitutes a designer's inference for the BA's stated requirement. Something only in the design and not in the ACs is a **gap in the ACs** — send it back to the BA rather than implementing it.

**The Impact summary is part of the DFA**, not a separate document — §9 of `dfa_template.md`. It records which modules are impacted, so Frontend and QA can both work from it.

**4. Frontend / Mobile** — *consumes* `tokens.json`, the Figma UI design, and the DFA for both the **API contract** and the backend **Impact summary** · *produces* implementation, and the **consolidated Impact Summary** — the single artifact QA receives, digesting the DFA's backend Impact summary together with the modules Frontend actually changed into one document covering the whole change · *exit gate* human-owned PR · *skills* `implement` (entry point), the tech's best-practices skills, `validate-implementation`.

**5. QA** — *consumes* ACs, the consolidated Impact Summary, DFA · *produces* test plan, test cases, traceability matrix, QA report · *exit gate* QA sign-off before release · *tooling* the `qa` tier in this hub is not yet populated.

---

## Iterations between Design, Backend and Frontend

**Not a one-way pipeline.** For the same task scope and requirements these three loop among each other as many times as it takes to make every artifact consistent — with each other, and with the task definition and its ACs. A second pass is a cross-check finding its target, not a failure.

Each pass checks that: the DFA's API contract supports every state the UI design shows · the UI design shows nothing the ACs do not require and nothing the API cannot supply · the data model supports every AC, not just the mockup's happy path · every artifact traces to an AC, and every AC is covered by some artifact.

| Conflict | Resolves toward |
|---|---|
| Design shows something the ACs don't require | the **ACs** — back to the BA to decide scope |
| Design needs data the API doesn't expose | the **DFA** — extend the contract |
| DFA contradicts an AC | the **ACs** — the DFA is wrong |
| An AC is ambiguous or missing | **back to the BA.** Never resolve it yourself |

**When you change an artifact on a later pass, bump its version** and re-check its consumers — `drift-check` finds the ones still pinned to the old version. An iteration that leaves a stale consumer behind has produced the inconsistency it was meant to remove.

The human phase-exit gate applies to the **final** handover, not to each internal pass.

---

## Pre-development: Zero Sprint

For a whole epic or milestone not yet scoped, the entry point is **`zero-sprint`**, not `implement` — it produces scope analysis, a DBML schema, DFA documents and C4 diagrams to surface requirement gaps and size the effort. It runs *before* the per-ticket flow above.

**Zero Sprint output is a scoping document, not a contract.** It is deliberately held at scoping altitude: entities and described columns, endpoints without schemas, no invented columns. Do not implement against it.

---

## Between scoping and development: the detailed DFA

Before a milestone is implemented it needs a DFA at **implementation altitude** — the design a ticket is actually built against. Entry point: **`dfa-generator`** (plus `c4-architecture-diagrams` where the architecture moves), one milestone or coherent feature set per run, budgeted inside that milestone's own estimate.

Two cases trigger it:

1. **Refine a Zero Sprint DFA.** The milestone is entering development, and two things have moved past that DFA: **questions raised and resolved during development**, and **the code as actually built** — more precise than any pre-development design because it has met the real world.
2. **No DFA exists at all.** Zero Sprint was never run — typically an ongoing project that adopted this workflow mid-flight, or a feature outside any scoped epic. Establish "no DFA" by **searching** (`docs/<EPIC>/`, `docs/dfa/<KEY>/`, `docs/zero_sprint/`, `.dbml`/`.puml` for the key, and the bare key across `docs/`) and record the paths searched — absence is a search result, not an assumption.

**Read the code as built before designing.** The schema as it actually exists, the real API surface, the patterns and seams the codebase already uses, and the decisions earlier tickets recorded (`docs/tickets/*/implementation_checklist.md`, ADRs, previous DFA Impact summaries). Record the commit or branch you read.

**Precedence — ranked per question, not globally:**

| Question | What wins |
|---|---|
| What must the system do? | the **ACs** in Jira and the Confluence spec |
| What does the system currently do? | **the code.** A DFA that contradicts it about what exists is wrong |
| What did we decide, and why? | the **decision log**, with who decided |
| What did we plan before starting? | the **Zero Sprint DFA** — an *input, never an authority* |

Where the code, a resolved question or an amended AC has moved past the Zero Sprint DFA, the detailed DFA **supersedes** it: record each divergence in a **delta table** classified as *resolved during development* · *superseded by code* · *superseded by requirements* · *still open* (with an owner). **Never overwrite the Zero Sprint DFA** — write a new document with `upstream:` pointing at it. The delta is what a re-estimate needs.

Depth is licensed here — every column with its type and constraints, full request/response contracts, per-flow sequence diagrams including error paths — but **every field, endpoint and rule must still trace to an AC, a recorded decision, or the code.** Depth is not invention. Migrations are named and ordered here, written during development. Every Zero Sprint open question is closed with an answer and who gave it, or reassigned to a named owner with a ticket. State a **re-estimate** wherever the detail changed the effort.

**Exit gate:** the Backend phase gate applies — a human reviews the DFA **before** implementation. If the re-estimate moved the milestone, that is a scope conversation with whoever accepted the Zero Sprint estimate.

---

## The three verification layers (AC9)

Distinct and **non-substitutable** — none replaces another:

| Layer | Owner | What it is |
|---|---|---|
| 1. **`validate-implementation` self-check** | the agent | lint, tests, acceptance cross-check, architecture conformance, secret scan — read output and iterate until green |
| 2. **CI gate** | the repo | required checks that cannot be skipped to merge |
| 3. **Human phase-exit approval** | a named human | the primary quality gate; recorded on the ticket |

An agent finishing layer 1 has produced *"ready for human review"* — never *"done"*.

---

## Where an agent fits

For Backend, Frontend and Mobile work the entry point is **`implement`**: it resolves the ticket's artifacts first, gates on what is missing, then plans, implements, writes the Impact Summary, and runs `validate-implementation`.

**Do not start from the ticket title.** Most of what you need is already in the ACs, a DFA, a Figma design, or a `tokens.json`; re-deriving it produces work that contradicts decisions the team has already made.

## When something is missing or wrong

- **A required input is missing** → stop and ask its owner (`artifacts.md` names them). Do not guess a business rule, an API shape, or a design value.
- **No DFA covers the work, or the only DFA is a Zero Sprint one** → produce or detail it first (the detailed-DFA section above), get it human-reviewed, then implement.
- **An artifact is wrong or unimplementable** → stop and say so. Feasibility problems go back to the artifact's owner; do not silently work around them.
- **The work does not fit the phase** → say which phase it belongs to rather than doing it here.
