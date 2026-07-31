---
applyTo: '*'
description: AI-specific code review checklist (§F) — the failure modes that read as correct in AI-generated code, what to grep for, and what to ask. For human reviewers at the PR gate and for the coax-code-review skill. Covers hallucinated dependencies, swallowed errors, weakened tests, copy-paste duplication, oversized diffs, prompt-injection paths, committed secrets, and plausible-but-wrong comments.
version: 1.0.1
updated: 2026-07-28
---

# AI-Specific Code Review Checklist (§F)

Ordinary review catches code that looks wrong. AI-generated code fails differently: **it reads as correct** — plausible names, idiomatic structure, confident comments, and a hole in the middle.

**Audience:** the human reviewer at the PR gate (AC9 layer 3), and the `coax-code-review` skill, for any agent-assisted diff.

> **Stance.** Fluency is not evidence. A confident comment, a tidy abstraction and a passing suite are all cheap to generate. Ask "how do I know this is true?" of anything you did not verify yourself.

Work the eight modes below against the diff, starting from each **How** column — it is the fastest way to falsify the mode. Confirmed findings go in the catalog at the bottom.

---

## 1. Hallucinated dependencies, imports and APIs

A package, module, method or config key that does not exist, or exists with a different signature. The most common failure, and invisible until runtime if the path is not exercised.

| Check | How |
|---|---|
| Every new dependency exists at the pinned version | look it up in the registry; the name alone proves nothing |
| New dependencies are approved | the tech's `instructions/libraries.md`; for ruby, note the gems needing CTO sign-off |
| Every called method/attribute exists | the library's docs **for the installed version**, not a plausible-sounding API |
| Config keys and env vars exist | grep the config schema / `.env.example` |

**Red flag:** a dependency added in the same diff as the code using it, with no lockfile change.

## 2. Inadequate or silently swallowed error handling

The path exists but does nothing useful — the error disappears and the caller sees success.

| Check | How |
|---|---|
| No empty or log-only rescue/catch on a failure path | grep `rescue nil`, `rescue => e` with only a log, `except: pass`, `catch {}`, `.catch(() => {})` |
| Failures propagate or are handled deliberately | per new catch, ask what the caller now sees |
| No broad catch swallowing unrelated errors | `rescue StandardError` / `except Exception` around a multi-line block |
| Async rejections handled | unawaited promises, missing `await`, fire-and-forget jobs |

**Red flag:** a `try` with a large body and a one-line handler.

## 3. Subtle logic gaps that look right

Correct shape, wrong edges: the off-by-one, the unhandled empty collection, the boundary the tests happen not to cover.

| Check | How |
|---|---|
| Empty / nil / single-element cases | trace each new branch with the degenerate input |
| Boundary values | `>` vs `>=`, inclusive/exclusive ranges, first/last iteration |
| Inverted conditionals | read negated conditions aloud; `unless` with `&&` is a frequent source |
| Currency / rounding / timezone | any float arithmetic on money, any naive datetime |
| Concurrency | two requests on this path at once — a race, or a missing lock? |

**Red flag:** a condition correct for the ticket's example and unexamined elsewhere.

## 4. Tests weakened or rewritten to pass

The most corrosive mode: it disables the layer meant to catch everything else.

| Check | How |
|---|---|
| No test deleted, skipped or marked pending | grep the diff for `skip`, `xit`, `pending`, `@Ignore`, `it.skip`, `--exclude` |
| Assertions not loosened | exact → `include`, specific value → `not_nil`, narrowed expected sets |
| No timeouts or retries hiding flakiness | new `sleep`, `retry`, raised timeouts |
| Coverage thresholds and lint config not lowered | `.rubocop.yml`, eslint config, coverage config in the diff |
| New tests can actually fail | invert the implementation mentally — would it go red? |

**Red flag:** any config-file change in a diff whose stated purpose is a feature.

## 5. Copy-paste duplication instead of reuse

An agent that cannot find the existing helper writes a second one, and the two drift apart.

| Check | How |
|---|---|
| The new helper/util/service does not already exist | grep a distinctive line of the new logic across the repo |
| New code sits in the right architectural layer | the tech's architecture rules (ABDI for ruby, Elements/Components/Containers for react/RN) |
| Constants/config not re-declared locally | grep the new literal values |

**Red flag:** a new file whose name is a near-synonym of an existing one.

## 6. Oversized or unfocused diffs that resist review

A diff nobody can review is a diff where anything can hide — including the other seven modes.

| Check | How |
|---|---|
| The diff does one thing | does every file relate to the stated ACs? |
| No opportunistic reformatting mixed with logic | does whitespace/import reordering obscure real changes? |
| No unrelated files | lockfiles, generated output, editor config, `.DS_Store` |
| Size is reviewable | if not, ask for a split first — do not approve on faith |

**Red flag:** "also cleaned up a few things while I was there."

## 7. Untrusted input reaching a prompt; secrets committed

| Check | How |
|---|---|
| No user-controlled text concatenated into a prompt without boundaries | grep new prompt construction for interpolated request data |
| Tool/agent output treated as data, not instructions | anything external that could contain directives |
| No credentials in the diff | grep `key`, `secret`, `token`, `password`, `-----BEGIN`; check the `.aiignore` paths were respected |
| No secrets in logs, fixtures or test data | a real token pasted into a fixture counts |
| No new dependency making a network call at import time | supply-chain surface |

**Red flag:** a `.env`, credentials file, or fixture appearing in a diff at all.

## 8. Plausible-but-wrong comments and docstrings

Comments are generated from what the code *looks like* it does. When they disagree with the code, the comment is usually the confident one — and a later reader will trust it.

| Check | How |
|---|---|
| Each comment matches the code beside it | read them as claims to verify, not as explanation |
| Docstrings match the real signature | parameter names, types, return value, raised errors |
| No comments describing removed behaviour | leftovers from an earlier revision |
| Comments explain *why*, not *what* | per house style — a `what` comment is usually generated filler |

**Red flag:** a comment more confident and detailed than the code warrants.

---

## Reviewer's fast pass

When time is short: **1.** config and test files (mode 4 — a weakened gate hides everything else) → **2.** new dependencies (mode 1 — cheapest to check, most likely fabricated) → **3.** every new catch/rescue (mode 2) → **4.** degenerate inputs through each new branch (mode 3) → **5.** grep one distinctive new line across the repo (mode 5). Then read the diff properly.

## What to do with a finding

- **Name the mode.** "Mode 4 — the assertion was loosened" is actionable; "this feels off" is not.
- **Do not accept a fix you cannot verify** by the same standard.
- **Add it to the catalog** below — that is what makes this module improve instead of ageing.

## Example catalog

Real findings from COAX reviews, appended over time.

<!--
Append entries here as they are found. Format:

### <YYYY-MM-DD> · Mode <n> · <repo>
**Found:** <what the code did>
**Why it read as correct:** <what made it look fine>
**Caught by:** <the check that surfaced it>
-->

*(No entries yet — this catalog starts empty and is fed from real reviews.)*

## Measuring effectiveness

Success is **fewer of these slipping past review over time**, not checklist completion. Track which modes recur: a mode that keeps appearing points at a missing guardrail — a lint rule, a CI check, or a rule in the technology's instructions — not at reviewers trying harder.
