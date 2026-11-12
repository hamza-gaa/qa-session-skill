# {{PROJECT}} Master QA Plan

Started {{DATE}}. This file is the memory between sessions: keep it current.
Status values: `todo` · `designing` · `ready` · `running` · `done` · `blocked (<why>)`.

**Session budget** (tune here). A session closes cleanly at whichever comes first:
| Limit | Value |
|---|---|
| Work items finished | 4 |
| Wall-clock time | 3 h |
| Bugs filed | 10 |
| Context compaction | close after the current item |
Then: self-review, plan/ledger/log updated, "Next session starts with" list, user runs `/clear` and starts again.

Priority rule for picking work each session:
1. Retests of bugs in `Ready For Test` (always first, keeps the dev loop moving).
2. Anything `blocked` whose blocker is now cleared.
3. The next `todo`/`ready`/`running` item in phase order, lowest phase first.
4. Re-run suites touched by new commits since their last run (regression).

**Risk focus.** <What real users depend on most; a Fail there is at least Major.>

## Phase 0: Environment & baseline
| # | Item | Status | Notes |
|---|---|---|---|
| 0.1 | Environment file filled in (URLs, accounts, browser profiles) | todo | |
| 0.2 | Logins work for every role | todo | |
| 0.3 | Smoke test of the main pages per role | todo | |

## Phase 1: Core functional suites (design, then run)
| # | Module | Spec | Suite | Status | Last run | Notes |
|---|---|---|---|---|---|---|
| 1.1 | | | | todo | | |

## Phase 2: Cross-cutting (permissions, data isolation, localisation, performance)
| # | Item | Status | Notes |
|---|---|---|---|

## Phase 3: Continuous (every session)
- Retests of `Ready For Test` bugs; regression for new commits.

## Phase 3a: Regression items (from new commits)
| # | Commit / area | Cases | Status |
|---|---|---|---|

## Phase 4: Deliverables
| # | Item | Status |
|---|---|---|

## Plan changes
| Date | Change | Reason |
|---|---|---|
| {{DATE}} | Plan created | first session |
