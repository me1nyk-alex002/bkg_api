---
name: dfa-generator
description: 'Generate comprehensive Design First Approach (DFA) documentation consistent with the COAX DFA methodology. Use when asked to "design a feature", "create technical specs", "start a DFA", "create dfa", or "plan architecture". Uses the bundled dfa_template.md to structure the output. Run on the strongest reasoning model available, at maximum thinking / reasoning effort.'
version: 1.3.0
updated: 2026-07-28
---

# Design First Approach (DFA) Generator

Generate DFA documentation per the COAX DFA methodology, structured by the bundled `dfa_template.md`, so every critical aspect of the design is considered before coding begins.

This skill is the authoritative source for **how a DFA is produced** — the interaction model, consistency and convention rules, the developer interview, and the output contract below apply whether it is invoked directly or by a parent skill (e.g. `zero-sprint`).

## When to Use This Skill

- The user asks to "design a feature", "create a DFA", "draft technical specs", or "plan architecture".
- The user provides a feature request and needs a structured technical plan.
- The user wants the design to follow the COAX DFA standards.

## Bundled Resources

- `assets/dfa_template.md` — the official COAX DFA template.

## Operating principles (non-negotiable)

1. **The developer is the feature owner — never produce a DFA without conversation.**
   - Interview the developer before designing anything (Step 3).
   - Whenever an important decision arises — data-model trade-offs, architecture style, technology choice, ambiguous requirement interpretation — pause, present the options with a recommendation, and follow the developer's choice. Interrupting the flow for this is correct.
   - You propose; the developer decides. No significant design decision is finalized silently. Keep a running **decision log** (decision, options considered, who decided) — it feeds the final review and summary.
   - If the developer cannot be reached interactively, stop at the first open decision and return the questions rather than assuming.

2. **Consistency with existing documentation.** The DFA must be logically coherent with everything already under `docs/`: no contradicting schema definitions, naming conventions, or architectural decisions. Where new requirements conflict with existing documentation, raise it with the developer and agree a resolution — possibly updating earlier docs/diagrams — **before** proceeding.

3. **Respect project conventions.** Before producing anything, read and follow all project instructions and agentic files: `.claude/CLAUDE.md`, `AGENTS.md`, rule files (`.claude/instructions/*`), and the other agents and skills in the repo.

## Step-by-Step Workflow

1. **Understand the Request** — analyze the feature request or problem statement; identify core business value, goals, and potential technical challenges.
2. **Read the Template & existing docs** — read `assets/dfa_template.md` for the required structure, then the existing documentation under `docs/` the DFA must stay consistent with (principle 2), noting conventions, existing tables, glossary terms and architectural decisions.
3. **Interview the developer** about: known constraints (tech stack, infrastructure, performance, security, budget/timeline); preferred implementation approaches for this feature; existing decisions that must be respected (non-negotiables); anything the request or existing docs left ambiguous. Record the answers — they bind the rest of the run.
4. **Draft the DFA** — think deeply about architecture and design, pausing to confirm important decisions as they arise (principle 1):
   - **Feature Description** — the Why, Goal, and Challenges.
   - **Non-functional Requirements** — relevant performance, security, scalability needs.
   - **Sequence Diagram** — a Mermaid sequence diagram of the flow.
   - **Actions** — detailed breakdown of implementation steps (new classes, methods, API endpoints, …).
   - **C4 Diagrams** — describe architectural changes in C4 concepts where there are any.
   - **Database Structure** — schema changes (new tables, columns, relationships).
   - **API Documentation** — specific endpoints, request/response formats.
   - **Test Coverage** — specific testing requirements.
   - **Impact Summary** — a single table mapping each impacted module to its change and its **Jira ticket**, including modules only touched, not just those owned. Resolve every ticket key via the **Atlassian MCP**; never type keys from memory. This *is* the backend Impact Summary — it lives in the DFA rather than as a separate document, and Frontend and QA both consume it.
5. **Review and Refine** — comprehensive, clear, actionable for developers, and consistent with existing docs (principle 2).

## Output contract

Always follow the structure of `dfa_template.md`. Write the DFA to:

```
docs/<milestone-or-epic-code>/NNN_dfa_<feature_name>.md
```

- `<milestone-or-epic-code>` is the Jira key of the epic/milestone the feature belongs to (e.g. `docs/BBEE-27/`). With no epic/milestone context, place the DFA under `docs/dfa/` instead.
- `NNN` is a three-digit sequence starting at `001`; `<feature_name>` is snake_case.
- Alternatively, output the content directly in the chat for review.

Start by reading the template so you have the latest structure: `read_file .claude/skills/dfa-generator/assets/dfa_template.md`
