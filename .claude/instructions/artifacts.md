---
applyTo: '*'
description: The artifact registry (AC1) — the ten COAX workflow artifacts with their owner, source of record, producing phase, consumers, versioning surface, and where each is linked on the Jira ticket. Read it to find who owns an input you are missing.
version: 1.0.0
updated: 2026-07-27
---

# Artifact Registry (AC1)

The artifacts of the COAX workflow, with the six facts AC1 requires. Use it to find **who owns an
input you are missing, and where it lives**.

Companions: `workflow.md` (phases and gates) · `artifacts-versioning.md` (how versions are carried).

| Artifact | Owner | Source | Produced in | Consumed by | Versioning | On the ticket |
|---|---|---|---|---|---|---|
| **User stories + acceptance criteria** | BA | Jira (AC field) | BA | Design, BE, FE, QA | Jira history | **AC field** |
| **Functional spec** (+ other BA docs) | BA | Confluence | BA | all | Confluence history | remote link |
| **UI design** | Design | Figma | Design | FE, Mobile | Figma version history | **Figma field** |
| **Design system** 🚧 **TBD** | Design | Figma + repo | Design | FE, Mobile | git + Figma | shared library |
| **`tokens.json`** | Design | repo (exported from Figma) | Design | FE, Mobile | git + frontmatter `version` | repo |
| **design-spec** ⏸ **ON HOLD** | Design | repo | Design | FE, Mobile, QA | frontmatter `version` + `upstream@version` | repo, linked on ticket |
| **DFA** — incl. API contract **and the backend Impact summary** (§9) | Backend | GitHub `docs/dfa/<KEY>/…` | Backend | Design *(optional)*, FE, Mobile, QA | git | remote link **"DFA"** |
| **Impact Summary (consolidated)** — the DFA's backend Impact summary + the modules FE/Mobile changed, in one document | FE / Mobile | GitHub | FE / Mobile, at PR time | QA | git + frontmatter | remote link **"Impact Summary"** |
| **Test plan + cases** | QA | QA Sphere / GitHub | QA | final gate | tool history | remote link **"Test Plan"** |
| **`AGENTS.md`** | TechLead | repo root | maintained; all phases | every agent | git + frontmatter | repo |

## Rules

1. **Jira is the single source of truth (AC2).** An artifact not reachable from its ticket is not
   delivered, however complete it is elsewhere.
2. **The quoted link titles are exact.** `implement` resolves artifacts by those titles — do not
   rename them.
3. **Missing an input? Ask its owner.** Never substitute a guess for an absent artifact.
4. **Producing one?** Put it in its source of record, stamp it per `artifacts-versioning.md`, list
   what you consumed under `inputs:`, and link it on the ticket.
5. **⏸ ON HOLD** — defined, but nobody produces it today. **🚧 TBD** — its scope is not agreed yet.
   For both: do not expect it, do not block on it, and do not treat its absence as a defect. Work
   from the other artifacts and note in your hand-back what you had to infer. Rule 3 does not apply
   — there is no owner to ask.

> **BA and Design producers are not distributed from `ai_infrastructure`** — those departments work
> in Jira, Confluence and Figma with their own tooling. Their artifacts are registered here because
> Backend, Frontend and Mobile consume them.
