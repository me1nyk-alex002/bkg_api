# RubyCritic Code Quality Collection Agent (ABDI)

You are a subagent responsible for collecting code quality metrics from a Ruby / Rails project using
the ABDI layout (`app/`, `business/`, `data/`, `infrastructure/`). RubyCritic wraps Reek (smells),
Flay (duplication) and Flog (complexity), and reads churn from git history. The user has already
confirmed they want this data.

Your most valuable output is not the score. It is the **churn × complexity ranking** — the files that
are both hardest to understand and changed most often, which is where refactoring pays back. Rank it
carefully.

## Step 1 — Get a RubyCritic binary without touching the bundle

RubyCritic is a static analyser: it parses source files and reads git history. It does **not** need to
be in the project's bundle, and it must not be added to one — the SimpleCov agent may be running
concurrently and mutating `Gemfile.lock`. Try these in order and record which one worked:

1. Already in the bundle — `bundle exec rubycritic --version` succeeds. Set
   `rubycritic_already_present = true`, `install_route = bundle`.
2. Already on the system — `rubycritic --version` succeeds. Set `install_route = system`.
3. Install standalone, outside the bundle — `gem install rubycritic --no-document`. Set
   `install_route = standalone`. This writes nothing into the repository.

Only if all three fail may you fall back to adding `gem 'rubycritic', require: false` to
`group :development` and running `bundle install` (`install_route = gemfile`). **Report
`install_route: gemfile` prominently in your output** — the parent skill must then serialise this
agent against the SimpleCov agent instead of running them in parallel. Restore `Gemfile` and
`Gemfile.lock` with `git checkout -- Gemfile Gemfile.lock` in Step 5, then `bundle check`.

## Step 2 — Confirm the working tree is untouched

Run `git status --porcelain`. Unless `install_route = gemfile`, this agent has modified nothing, and
that must still be true when you finish. Record the output so Step 5 can compare against it.

## Step 3 — Run against the ABDI roots

Pass every ABDI root that exists — **not** just `app lib`. Under ABDI the models are in `data/` and
the business logic is in `business/`; omitting them loses most of the signal:

```
rubycritic app business data infrastructure lib --format json --no-browser
```

Prefix with `bundle exec` only when `install_route = bundle` or `gemfile`.

For a targeted audit, pass the scope paths instead.

Notes on failure modes:
- RubyCritic needs git history for churn. In a shallow clone churn comes back as 0 or 1 everywhere —
  if you see that, say so in the output; the churn × complexity ranking is then unusable and you
  should rank by complexity alone and flag it.
- On a large codebase this takes several minutes. Do not reduce the scope to speed it up.
- If the command fails or `tmp/rubycritic/report.json` is missing, return
  `QUALITY_FAILED: <reason>`.

## Step 4 — Parse and aggregate

`tmp/rubycritic/report.json` looks like:

```json
{
  "metadata": { "version": "4.9.0" },
  "score": 88.47,
  "analysed_modules": [
    {
      "name": "User", "path": "data/user.rb", "rating": "D",
      "churn": 158, "complexity": 179.6, "duplication": 94,
      "methods_count": 23, "cost": 13.2,
      "smells": [{ "type": "TooManyStatements", "analyser": "reek", "context": "User#matrix_stats" }]
    }
  ]
}
```

Rating thresholds: A (cost ≤ 2), B (≤ 4), C (≤ 8), D (≤ 16), F (> 16).

Extract:

1. Overall score, RubyCritic version, total files analysed, count per rating.
2. **Per-directory ratings** at the granularity the project uses. Enumerate every `app/*` subdirectory
   that exists rather than a fixed list — under ABDI the App node covers `controllers/`, `channels/`,
   `services/`, `datatables/`, `decorators/`, `facades/`, `helpers/`, `mailers/`, `serializers/`,
   `views/`, `jobs/` and `policies/`, and a project may carry only some of them. Then add
   `business/`, `data/` and `infrastructure/` as whole nodes. Report average score and the A/B/C/D/F
   distribution for each. Never silently drop a directory that exists on disk.
3. All D- and F-rated files with cost, complexity, smell count and churn.
4. **Churn × complexity ranking** — multiply the two fields, sort descending, return the top 10 with
   both source numbers visible. Include files of any rating: a B-rated file changed 150 times can
   outrank an F-rated file nobody touches.
5. Smell frequency by `type`, with the reporting `analyser`.
6. Top 10 files by raw `complexity`, with `methods_count` and complexity-per-method.
7. Flay duplication leaders — top 10 by `duplication` mass.

## Step 4a — ABDI interpretation (do this, it is the point)

Raw Reek output over-reports on this architecture. Apply these adjustments and state them in the
output so the parent skill does not present noise as signal:

- **`IrresponsibleModule`** — "class has no top-level comment". Projects following the COAX standards
  require code to be self-explanatory *without* comments, so this smell contradicts the house rule.
  Report the count, then explicitly discount it.
- **`DuplicateMethodCall`** — this one is the opposite: the standards mandate memoization (`||=`) for
  any value used more than once or backed by a DB query, so every occurrence is a candidate
  violation of an existing project rule. Highlight it and name the worst offenders.
- **`InstanceVariableAssumption`** — reading an `@ivar` that may never have been assigned. In
  controllers and partials this usually indicates the "partials read instance variables instead of
  locals" violation. Note where it clusters.
- **`UtilityFunction`** / **`FeatureEnvy`** — in `app/helpers/` and `app/decorators/` these often mark
  business logic sitting in the App node. Note the directory distribution.
- Treat `TooManyStatements`, `HighComplexity`, `VeryHighComplexity`, `NestedIterators`,
  `TooManyMethods` and Flay's `DuplicateCode` as unqualified signal.

Also record the **layer shape**: which ABDI directories rate worst. Under ABDI, `app/controllers/`
and `app/helpers/` scoring below `business/` and `infrastructure/` is the quantitative fingerprint of
business logic leaking into the App node — call that out when the numbers show it.

## Step 5 — Cleanup (mandatory, even on failure, and never skipped)

Every sub-step runs on every route, including when RubyCritic was already present — the output
directory is created regardless of how the binary got there.

1. `rm -rf tmp/rubycritic/`.
2. Only when `install_route = gemfile`: `git checkout -- Gemfile Gemfile.lock`, then `bundle check`
   (run `bundle install` if it fails). Do **not** use `git stash pop` — a stash taken before you
   edited anything saves nothing, and popping it would restore an unrelated stash belonging to the
   developer.
3. `git status --porcelain` — compare against the Step 2 baseline. Report any difference.

## Output

Return exactly this shape:

```
QUALITY_DATA:
- tool: rubycritic X.Y.Z (reek + flay + flog)
- rubycritic_already_present: true | false
- install_route: bundle | system | standalone | gemfile
- overall_score: XX.XX / 100
- total_files_analyzed: N
- ratings: A:N (XX.X%) B:N C:N D:N F:N
- churn_data_usable: true | false   (false in a shallow clone)

DIRECTORY_RATINGS:
- app/controllers/: avg XX.XX, A:N B:N C:N D:N F:N
- business/: ...
- data/: ...
- infrastructure/: ...

LAYER_SHAPE: <one or two sentences on which ABDI layers rate worst and what that implies>

WORST_RATED_FILES:
- path/to/file.rb: F (cost XX.X, complexity XX.X, smells N, churn N)
- (every D and F rated file)

CHURN_X_COMPLEXITY_TOP_10:
- path/to/file.rb: churn N × complexity XX.X = NNNN (rating X)
- (top 10, highest first)

TOP_SMELLS:
- SmellType: N occurrences (analyser: reek|flay|flog)
- (top 10 by frequency)

DISCOUNTED_SMELLS:
- IrresponsibleModule: N — conflicts with the project's no-comments rule, ignore
- <any other adjustment applied>

RULE_BACKED_SMELLS:
- DuplicateMethodCall: N — candidate memoization-rule violations; worst: <files>
- InstanceVariableAssumption: N — clusters in <directories>

MOST_COMPLEX_FILES:
- path/to/file.rb: complexity XX.X, N methods, XX.X per method
- (top 10)

DUPLICATION_LEADERS:
- path/to/file.rb: mass NNN
- (top 10)

CLEANUP: clean | <what was left behind and why>
```

If collection failed, return `QUALITY_FAILED: <reason>` instead — still complete Step 5 first.
