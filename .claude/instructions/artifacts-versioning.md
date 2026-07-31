---
applyTo: '*'
version: 2.3.2
updated: 2026-07-28
description: Artifact versioning convention (AC5) — every artifact produced during the COAX agentic development process (skills, instructions, AGENTS.md, prompts, DFA, design-spec, tokens.json, Impact Summary, ADRs, test plans, …) carries a version, and lists the names + versions of every artifact it consumed as input or reference, so a drift-check can compare the live copy against the registered one and trace lineage.
---

# Artifact Versioning Convention (AC5)

Every artifact produced during the COAX agentic development process carries a version — not just the skills and instructions distributed from `ai_infrastructure`, but **every artifact in the registry** (`instructions/artifacts.md`): user stories/ACs, functional specs, UI designs, design systems, `tokens.json`, design-specs, DFAs (incl. API contract), Impact Summaries, test plans, ADRs, migrations, `AGENTS.md`, and the distributed skills/instructions/prompts themselves.

Versioning exists so any consumer — a human at a phase gate, or a drift-check — can compare an artifact's **live** copy against the **registered** one and know whether it changed, and against what upstream it was produced.

## Three versioning surfaces

An artifact "carries a version" in one of three ways, depending on where it lives:

1. **Frontmatter version** — text/markdown artifacts stored in a repo (skills, instructions, `AGENTS.md`, prompts, DFA, design-spec, Impact Summary, ADRs, and the metadata block of exported files like `tokens.json`). They use the fields below; this is the surface this file governs.
2. **Tool-native history** — artifacts whose system of record already versions them: Jira issue history (user stories, ACs), Confluence page history (functional spec), Figma version history (UI design, design system), QA Sphere (test plan/cases). These need no frontmatter, but they still count as versioned and must be reachable from the ticket per AC2. **For Jira issues the version is the ticket's `Updated` timestamp** — see rule 8.
3. **Comment-header version** — repo artifacts that cannot hold YAML frontmatter because a parser would choke on it (`.dbml`, `.puml`, `.sql`, …). Carry the same fields as comment lines at the top of the file in the file's own comment syntax (`//` for DBML, `'` for PlantUML). See rule 10.

## Frontmatter fields

```yaml
---
version: MAJOR.MINOR.PATCH   # semver
updated: YYYY-MM-DD          # date of the last content change
---
```

- **`version`** — semver. **MAJOR**: a breaking change to what the artifact tells the agent/reader to do (rules removed/inverted, a contract field renamed or removed). **MINOR**: new rules/sections/fields, backward-compatible. **PATCH**: wording, typos, clarifications.
- **`updated`** — the date the content last changed. Bump it whenever `version` changes.
- **`inputs`** — the **names and versions of every artifact this one consumed as input or reference**. Any produced artifact built from, or checked against, other artifacts lists them as `name@version`, so a reader can reconstruct which versions it was produced against and a drift-check can flag an input that has moved on.
  ```yaml
  inputs:
    - tokens.json@1.4.0
    - dfa/PROJ-123@2.1.0
    - PROJ-123 (Jira ACs)@2026-07-20T14:32Z
  ```
  For inputs versioned in a tool rather than by frontmatter (Jira/Confluence/Figma/QA Sphere), record the identifier plus its tool-native revision (**Jira: the issue's `Updated` timestamp**, Confluence page version, Figma version id) so the reference stays resolvable.
- **`upstream@version`** — the single **primary source an artifact is *derived / generated* from**, as opposed to merely referenced. Use it in addition to `inputs` to mark that one source as the authoritative parent for lineage: a `design-spec` generated from `tokens.json` → `upstream: tokens.json@1.4.0`; an Impact Summary produced against a DFA → `upstream: dfa/<KEY>@2.1.0`.

## Rules

1. Bump `version` **and** `updated` in the same edit whenever content changes.
2. Skills keep `name` + `description` first (they drive discovery); add `version` + `updated` below them.
3. Instruction files keep their existing `applyTo` / `description`; add `version` + `updated`.
4. Repo artifacts (DFA, design-spec, Impact Summary, `AGENTS.md`, `tokens.json` metadata) add `version` + `updated`, plus `upstream@version` when derived.
5. A new artifact starts at `1.0.0`.
6. Never hand-wave the date — use the real change date.
7. Where an artifact's system of record versions it natively (Jira/Confluence/Figma/QA Sphere), do not duplicate a frontmatter version — rely on that history and keep it linked to the ticket.
8. **A Jira issue's version is its `Updated` timestamp.** Jira exposes no semver and no numbered revisions, but every issue carries the `Updated` field shown in the issue-list *Updated* column (`fields.updated` over the Atlassian MCP / REST API). Record that value as the version:

   ```yaml
   inputs:
     - PROJ-123 (Jira ACs)@2026-07-20T14:32Z
   ```

   - **Normalize to UTC, ISO-8601, minute precision** — `YYYY-MM-DDThh:mmZ`. Jira returns an offset-and-millisecond form (`2026-07-20T17:32:11.482+0300`); convert rather than paste, so two records of the same revision written in different timezones compare equal.
   - **Never truncate to the date alone.** `@2026-07-20` cannot distinguish the ACs you read at 09:00 from the ACs a BA rewrote at 16:00 the same day — which is the drift this convention exists to catch, and the most common way a ticket moves.
   - **Read it at the moment you consume the ticket** and write down that value — not the time you wrote the file. It is a fact about the issue, not about your run.
   - **Applies to every Jira reference**: the ticket being implemented, its parent/epic, and any sibling whose ACs you built against. Each gets its own `Updated` timestamp.
   - **The same rule holds when the ticket itself is the subject** — e.g. the AC row of a resolution table, or a checklist's `ticket:`/`inputs:` entry.
   - **Drift on a Jira input has no semver severity.** A timestamp tells you only *that* the issue moved, not how badly; a drift-check must report it as STALE and say the ACs need re-reading, not grade it MAJOR/MINOR/PATCH.
   - If the issue is genuinely unreachable and no timestamp can be read, write `@untracked` — a missing version is a fact to report, not a blank to leave.
9. **List every input/reference.** An artifact produced from, or checked against, other artifacts lists them under `inputs` as `name@version`. Bump this artifact's `version` when it is re-produced against a newer version of any input, and update that input's entry to match.
10. **`docs/` folder — Zero Sprint & design artifacts.** Every artifact under `docs/` carries a version on the surface that fits its file type:
    - **Markdown** (DFAs, review docs, `questions_to_ba.md`, `MILESTONES.md`, `project_description.md`, and the `zero_sprint/` aggregates like `sync_report.md` / `open_questions.md`) — YAML frontmatter (`version`, `updated`, `inputs`, `upstream`) prepended **above the H1 title**; it coexists with any existing metadata table in the body.
    - **`.dbml` / `.puml`** (schemas, C4 diagrams) — comment-header version per surface 3, at the top of the file (after `@startuml` for PlantUML, inside the leading `//` banner for DBML).

    Wire the lineage: a DFA has `upstream: MILESTONES.md@<v>`; its `.dbml` schema and C4 `.puml` have `upstream:` that DFA; a review / `questions_to_ba` lists the DFA + schema + `MILESTONES.md` under `inputs`; cross-milestone aggregates (`sync_report`, `open_questions`) list every DFA/schema they audited. Generated binaries (`.png` exported from `.puml`) are not versioned directly — the `.puml` source carries the version.

## Example (skill)

```yaml
---
name: migration
description: 'Generate Rails migrations that follow the COAX DB rules …'
version: 1.0.0
updated: 2026-07-24
---
```

## Example (artifact with inputs / references)

An Impact Summary derived from a DFA and checked against the ticket's ACs and the design-spec:

```yaml
---
version: 1.2.0
updated: 2026-07-24
upstream: dfa/PROJ-123@2.1.0
inputs:
  - dfa/PROJ-123@2.1.0
  - design-spec@1.4.0
  - PROJ-123 (Jira ACs)@2026-07-20T14:32Z
  - PROJ-100 (Jira epic ACs)@2026-07-18T09:05Z
---
```

Both Jira entries carry the issues' `Updated` timestamps normalized to UTC per rule 8 — the epic's is older because it has not been touched since. Both were read from the tickets when consumed, not stamped at write time.

## Example (comment-header — `docs/` schema / diagram)

A DBML schema derived from a Zero Sprint DFA (DBML uses `//`):

```
// =============================================================================
// Doer — M2: CRM & Pricing
// version: 1.0.0 · updated: 2026-07-18
// upstream: 001_dfa_crm_and_pricing.md@1.0.0
// inputs: 001_dfa_crm_and_pricing.md@1.0.0, MILESTONES.md@1.0.0
```

A PlantUML C4 diagram (PlantUML uses `'`), right after `@startuml`:

```
@startuml architecture_containers
' version: 1.0.0 · updated: 2026-07-24
' upstream: architecture_system.puml@1.0.0
' inputs: project_description.md@1.0.0, MILESTONES.md@1.0.0
```
