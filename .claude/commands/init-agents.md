---
name: 'Init Project AGENTS.md'
description: 'Generate or refresh the repo-root project memory file (AGENTS.md, agents.md open standard) with the product/domain description, the AC11 routing block, project-specific rules and boundaries — following the ai_infrastructure standard. Use when asked to "init agents", "create AGENTS.md", "set up project memory", "generate CLAUDE.md", or onboarding a repo to the agentic workflow.'
version: 1.0.2
updated: 2026-07-28
---

# Init Project AGENTS.md

Generate (or refresh) the **repo-root `AGENTS.md`** — the project's own memory file, and the **project-owned** counterpart to the technology-wide rules synced from `ai_infrastructure` (at `.claude/CLAUDE.md`, regenerated on every sync). Never put project-specific values in the synced file — they belong here in the repo root, where sync never overwrites them.

$ARGUMENTS

## Rules

- **Ask the developer first — do not guess.** The routing links and the product/domain description come from the developer. Request them in chat (step 2) and wait for a reply before writing.
- **Do not fabricate routing values or project facts.** For anything the developer doesn't provide and you can't verify from the repo/connectors, write `TODO(<field>)` — never invent one.
- Where the Atlassian / Figma / Observer / GitHub connectors are authorized, look values up to pre-fill and to confirm what the developer pastes — but still ask; the developer decides.
- **Do not duplicate** the technology-wide rules from `.claude/CLAUDE.md` — reference them.
- Keep it project-specific: what is unique to THIS repo and must not be shared to others.

## Steps

1. **Analyze the codebase** — stack, entry points, domains/modules, and how it builds and tests. Read any existing `README`, `AGENTS.md`, or `.claude/CLAUDE.md` first so you extend rather than overwrite.

2. **Ask the developer for the inputs** — one message in chat asking them to paste or link everything you need, then **wait for their response**:
   - **Routing links** (paste each, or say "none"/"skip"): Jira project, Confluence space, Figma file(s), Observer project, related repos (frontend / backend / mobile / infra), deploy targets (staging / production).
   - **Project & domain description and existing artifacts** — the text or links for whatever exists: product/domain overview, README, DFA / design docs, API contracts, architecture notes, data model / glossary, onboarding docs. Anything describing what this project is and how it works.
   - **Project-specific rules, boundaries, and quality bar** they want enforced (or "use defaults").

   Make clear: reply with whatever exists, say **"skip"** for anything they don't have, and you'll leave `TODO(...)` for the gaps. Do not block indefinitely — if they say "just use what you can find", proceed with connector/repo data and `TODO`s.

3. **Merge the inputs** — developer's values first; then verified repo/connector data; otherwise `TODO(<field>)`.

4. **Fill the template** below from the merged inputs.

5. **Write** the result to the repository-root `AGENTS.md`.

6. **Wire the tool memory** so the project file and the synced tech rules compose:
   - **Claude Code:** create/append a repo-root `CLAUDE.md` containing exactly two import lines — `@AGENTS.md` and `@.claude/CLAUDE.md` — so both load automatically.
   - **Other tools:** `.claude/CLAUDE.md` remains the tool's auto-loaded memory (the synced tech rules); this root `AGENTS.md` is the project layer the team maintains alongside it.

7. **Report** the file written and every `TODO(...)` still open, so the developer knows what is left to fill in.

## Template (required sections — AC11 / DoD §D)

Produce the root `AGENTS.md` with these sections as literal `##` headings, filled from the codebase analysis:

- **Title** — `# <Project name> — Agent Instructions`
- **`## Project & domain`** — 1–3 paragraphs: what the product is, the business domain, the architecture in brief.
- **`## Routing`** — a single YAML block (below). One `key: value` per route; full URLs; `TODO(<key>)` for anything unknown — never invent a value. One key per related repo (`frontend_repo`, `backend_repo`, `mobile_repo`, …). Deploy targets (`staging`, `production`) are read-only context — agents never deploy.
- **`## Build & test`** — the exact commands an agent runs to build, test and verify THIS repo. These override the `validate-implementation` skill's defaults; omit the section to use the defaults.
- **`## Project-specific rules`** — conventions and "we don't do X because…" unique to this project.
- **`## Boundaries`** — what AI must not touch (prod config, billing, migrations).
- **`## DoD / quality bar`** — perf / a11y / security expectations for this project.
- **`## Shared technology rules`** — note that the technology-wide rules are synced from `ai_infrastructure` at `.claude/CLAUDE.md` (imported for Claude via the root `CLAUDE.md`); do not duplicate them.

The `## Routing` block uses exactly this shape (replace values, or `TODO(<key>)` if unknown):

```yml
jira: <url or TODO(jira)>
confluence: <url or TODO(confluence)>
figma: <url or TODO(figma)>
observer: <url or TODO(observer)>
frontend_repo: <url or TODO(frontend_repo)>
backend_repo: <url or TODO(backend_repo)>
staging: <url or TODO(staging)>
production: <url or TODO(production)>
```

Produce only the project memory file(s). Do not scaffold code or other files.
