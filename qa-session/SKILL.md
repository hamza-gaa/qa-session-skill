---
name: qa-session
description: The standard QA session routine, run only when the user types /qa-session. Orients from the master plan, syncs with builds, the bug tracker and docs, revises the plan, does the next work items autonomously (test runs, bug filing, retests), then reviews and logs progress. All project-specific paths and values come from the project's qa-session config file.
argument-hint: "[optional focus, e.g. 'attendance' or 'retests only']"
disable-model-invocation: true
---
<!-- qa-session © 2026 Hamza Gamal, commercial license, see LICENSE. Redistribution prohibited. -->

# /qa-session: one QA session, start to finish

Focus from the user (optional): `$ARGUMENTS`

## 0. Load the project config (always first)
Read the config file: `.claude/qa-session.config.yaml` in the project root (fallback: `qa-session.config.yaml`
in the project root). Every `<config: key>` below means "the value of that key in the config".
- **No config file:** copy `qa-session.config.yaml` from this skill's folder to
  `.claude/qa-session.config.yaml`, fill in what you can learn from the project (README, CLAUDE.md, repo
  layout), ask the user only for the values you can't find (bug-tracker project, test environment URL),
  then continue.
- **State files missing** (`<config: files.*>`): create each one from `templates/` in this skill's folder.
  Replace `{{PROJECT}}` and `{{DATE}}`. Then continue. The first session of a new project usually has
  only Phase 0 (environment and baseline) in the plan.
- A config key that is empty or `none` turns that step off (e.g. no `bug_tracker` → skip Jira steps).

Work autonomously. Invoking `/qa-session` approves this whole session's testing, test-data changes in the
test environment, test docs and bug-tracker work (create / comment / transition issues in
`<config: bug_tracker.project>`). Do not ask for confirmation. Ask only when blocked (a missing URL or
account that the login skill can't fix, or a product decision). Commit and push the test-case repo only if
`<config: test_cases.auto_push>` is true. The project's hard rules (`<config: rules>` and the project's
CLAUDE.md) always apply: test only in `<config: environment>`, never in `<config: environment.never_test>`,
never edit the app repos, and type credentials only through the login skill.

## Context economy (applies to every step)
Every turn re-reads the whole conversation, so anything that enters the main context early is paid for
again on every later turn. The main session is a **coordinator**: it reads state, decides, delegates and
records. The heavy work happens in fresh contexts that return a short report.
- **One work item = one fresh subagent.** Hand each work item (change impact, a design, a suite run, a
  retest batch) to a subagent: `<config: agents.executor>` / `<config: agents.analyst>` if set, otherwise
  a `general-purpose` subagent. Give it the full path of the procedure file, the config values it needs,
  the case IDs and the run folder. It writes results to files and replies in **at most 15 lines**: totals,
  case IDs that failed or were blocked (one line each), bug drafts or keys, questions. Read that report
  and the results file's totals; never ask for transcripts or full file contents back. Browser subagents
  run one at a time when `<config: browser.shared_selection>` is true. Do the work in the main session only
  if `agents.executor` is `main`, or the subagent tool is unavailable.
- **Read pages as text, not pictures.** To find elements and check results, use text tools first
  (`find`, `read_page`, `get_page_text`, or one `javascript_tool` call returning compact JSON such as
  `{url, heading, toast, rowCount, errorText}`). Take a screenshot only for visual or layout/RTL checks, as
  evidence for a Fail, or when the text tools can't tell what's on screen. Never screenshot just to confirm
  a click worked.
- **Fewer, fuller turns.** Put several steps into one `browser_batch` call, check several expectations in
  one script, run independent commands in one Bash call, and send several case-status updates in one call
  when the status command accepts them.
- **Read only what you need.** Never `cat` a whole state file that grows (session log, ledger, results):
  read its tail or the matching rows (`tail`, `grep`, `sed -n '/^## /,…'`). Read the config once per
  session. Read app source as diffs of the files that matter, not whole files.
- **Ask tools for less.** Jira searches request only the fields you use (`key, summary, status, priority,
  updated`) and a limit; read one issue in full only when you act on it.

## 1. Orient (read, don't act)
- Note the session start time and the budget from the plan ("Session budget"; defaults in `<config: budget>`).
- Read `<config: files.plan>` and `<config: files.backlog>`; from `<config: files.session_log>` only the last
  2 entries (``sed -n "$(grep -n '^## ' F | tail -2 | head -1 | cut -d: -f1),\$p" F``); from `<config: files.bug_ledger>` only rows
  that are not closed (`grep -v` the done / rejected statuses). Leave `<config: files.environment>` to the
  work item that needs it. Placeholders like `$P` in the config's commands are defined in comments next to
  them. Check for an unfinished run (`<config: files.runs_dir>/*/results.md` with cases not yet executed).
- Test-case state: per `<config: test_cases>`. Read the index (cases per suite, last pass, never run) and
  list the unrun and failed cases of the focus module (`<config: test_cases.commands.list>`).

## 2. Sync with the world
**Baseline.** Changes are measured from the shas in the last session-log entry: its `Builds:` line (one sha
per app repo) and its `Docs:` line (the planning repo's sha). Use shas, not dates or file times. A repo with
no sha in the log falls back to `--since=<last session date>`.
- **Builds:** for each repo in `<config: repos>`, run `git -C <path> fetch origin`, then
  `git -C <path> log --oneline <last sha>..origin/<branch>` and
  `git -C <path> diff --stat <last sha>..origin/<branch>`. Never pull, checkout or merge: the app repos are
  the developer's working trees, usually on another branch. The detailed reading happens in step 2b.
- **Shared test cases** (if `<config: test_cases.repo>` is set): `git -C <repo> pull --ff-only`, then
  `git -C <repo> log --oneline --since=<last session> -- <config: test_cases.path>`. Fold teammates' new or
  changed cases and results into the plan. Ignore `<config: test_cases.ignore>`.
- **Bug tracker:** issues in `<config: bug_tracker.statuses.ready_for_test>`, plus issues created or
  updated since the last session. Refresh their statuses in the ledger.
- **Documents** (pull first, then compare, so nothing pulled this session is missed later):
  - If `<config: docs.planning_repo>` is set: `git -C <repo> fetch origin`, then `git -C <repo> pull --ff-only`.
    If the pull refuses (the local branch diverged), leave the repo alone, compare against
    `origin/<branch>` as well as local `HEAD`, and note the divergence for the user.
  - For each path in `<config: docs.specs>` inside that repo (path relative to the repo):
    `git -C <repo> diff --name-status <last Docs sha>..HEAD -- <path>`, plus
    `git -C <repo> status --porcelain -- <path>` for local edits not committed yet. Record the repo's
    `HEAD` sha for the session log's `Docs:` line.
  - Spec paths outside any git repo fall back to `find <path> -newer <config: files.session_log>`.
- **Browsers:** if `<config: browser.profiles>` is set, list the connected browsers and map them to roles.

## 2b. Change impact (always, before anything else)
Turn the raw changes from step 2 into a list of what changed for the user. Write it to
`<config: files.runs_dir>/<today>-changes/impact.md`, even when it says "no changes", so the decision is on
record. When there are new commits or doc changes, give this step to a subagent (see Context economy) with
the repo paths, branches and baseline shas; it reads the diffs, writes `impact.md` and replies with the
New / Changed / Removed / Fix rows only. The main session never reads the diffs itself.
1. **Read the changes, not only the commit messages.** For each repo with new commits, read the diffs of the
   files a user can feel: routes and pages, templates and components, copy and translation files,
   controllers and endpoints, the API contract, migrations, permissions and roles, configuration such as
   feature flags or prices. For each changed document, read the diff itself
   (`git -C <repo> diff <last sha>..HEAD -- <file>`), not just its name.
2. **Classify each change** as one of:
   - **New** feature, screen, endpoint, role or user flow;
   - **Changed** behaviour, flow, rule, copy, validation, permission or error;
   - **Removed** feature or flow;
   - **Fix** (names a tracker key or matches a ledger bug → goes to the retest item);
   - **No user impact** (refactor, tests, CI, dependencies, docs typos). Say why in one line.
   Join a code change and a document change that describe the same thing into one row.
3. **Find the affected cases** for each New / Changed / Removed row (`<config: test_cases.commands.find>`
   with the feature's words, or read the suites). Write down, per row: the module, the source (commit shas,
   document and section, decision id), the existing cases it touches, and the action:
   **add** cases, **update** cases (the case ID stays), or **retire** cases.
4. **Spec and build out of step.** A document change whose code isn't on `<branch>` yet: design the cases
   now, but leave them Not run with Notes `awaiting build - <doc / decision>`, and don't run them until the
   code lands. A code change that no document describes: design cases from the code's behaviour and put a
   question under "Questions for the product owner" in the impact file (if a defect hides in it, it is an
   enhancement request, not a bug, until a document says otherwise).

## 3. Review & revise the plan
Update the plan before working, and log every change in its **Plan changes** table:
- every New / Changed / Removed row of the impact list → a **change** work item for its module (one per
  module: design = add + update + retire, then run). A changed doc also marks its suite `designing` again;
- new commits in an area already `done` with no case changes needed → a regression item; blocker cleared → unblock;
- a module whose last run found many bugs → schedule an exploratory session there.
**Order:** change work items always come first, highest risk first, then the plan's **priority rule**
(retests next). A focus argument reorders the work after the change items, unless it excludes design
outright (e.g. "retests only"). If the change items don't fit in this session's budget, do the riskiest
ones and put the rest at the top of "Next session starts with".
Tell the user in 3–5 lines what changed since last time (new / changed / removed features and flows) and
what this session will do. Then start; don't wait for a reply.

## 3b. Module focus: design before you run
When a module is in focus (argument, plan or a change work item), never just re-run what exists. A change
work item first applies its rows from the impact list:
- **update** each existing case whose expected behaviour changed, in place, with the same ID
  (`<config: test_cases.commands.update>`): steps, preconditions, expected result and priority as needed,
  citing the source in the reason;
- **retire** cases for removed behaviour (`<config: test_cases.commands.retire>`); never delete or renumber;
- **add** cases for new features and flows, with negatives as in the gap list below.
Then continue with the full review below, in this order:
1. **Coverage review.** Read the module's spec (`<config: docs.specs>`), the existing cases for it (plus
   related cases in other suites), open bugs and stories in the area, and recent commits. Rank the module's
   capabilities by likelihood × impact (`<config: technique_skills.risk>` if installed) and map every
   requirement or rule to cases (`<config: technique_skills.traceability>`).
2. **Gap list.** Requirements with no case, risky areas with thin coverage, recent commits without a
   regression case, missing negatives: permission via URL and API, data isolation (tenant, account,
   workspace), boundaries, empty states, cross-role visibility, localisation. Add the project's own
   checks from `<config: focus_checks>`.
3. **Generate the missing cases** with `<config: skills.design>`, using equivalence classes, boundary
   values and decision tables (`<config: technique_skills.design>`). New cases follow
   `<config: test_cases.id_format>` and go into the module's suite. Report "n new cases".
4. **Run** existing and new cases with `<config: skills.run>`, highest risk first.
5. **Explore.** Run one time-boxed charter on the riskiest area (`<config: technique_skills.exploratory>`).
   Anything worth repeating becomes a new case.
Designing the gaps of a module counts as one work item; running it counts as another. Technique skills
guide the method; the config's file locations, ID convention and tracker rules always win.

## 4. Do the work, one item at a time
Built-in procedures live in this skill's `procedures/` folder. Read the one you need when an item calls
for it (not before), and follow it:
| Work item | Procedure | Override |
|---|---|---|
| Retest bugs waiting for QA | `procedures/retest.md` | `<config: skills.retest>` |
| Execute a suite / cases / exploratory charter | `procedures/run.md` | `<config: skills.run>` |
| File a single finding | `procedures/bug.md` | `<config: skills.bug>` |
| Design test cases | `<config: skills.design>`, or the `analyst` agent, one per section | |
| Deliverables (report, manual) | `<config: skills.report>` / `<config: skills.manual>` | |
If the override in the config names an installed skill, use that skill instead of the built-in
procedure. `builtin` (or empty) means the built-in procedure. For design and deliverables, `inline` means
do the job yourself with the same rules (evidence, ledger, Status updates).
Each item goes to a fresh subagent as described under Context economy: tell it to read the procedure
(give the full path) and pass the config values it needs. It sets case statuses and files bugs itself; the
main session updates the plan and ledger from its report.
- A work item is one retest batch, designing one module, or executing one suite (or about 25 cases).
- Group browser work by role and switch roles with the profile mapping. If a profile is logged out, log
  it back in with `<config: skills.login>`. Ask the user only if that fails (OTP, missing credentials),
  and meanwhile continue with work that doesn't need that role.
- Write each case's Status (`<config: test_cases.status_format>`) as soon as the case finishes
  (`<config: test_cases.commands.status>`). Evidence (screenshots, failing request, console error) goes to
  `<config: files.runs_dir>/<date>-<suite>/`. A case is only Pass or Fail after it ran in this session.
- Mark everything you create in the test environment with `<config: environment.data_prefix>`.
- **Save progress after every item**: plan status, results file, ledger, and a commit and push of the
  test cases if `auto_push` is on. A session can end at any moment without losing work.
- Keep going until the user stops you, a **session budget** limit is hit, or nothing actionable is left.

## Session budget (values live in the plan → "Session budget"; defaults in `<config: budget>`)
Track from the start of the session: work items finished, wall-clock time, bugs filed. Close the session
(step 5) at whichever comes **first**:
- **Work items** reach the budget (default 4). A retest batch, a design and a suite run each count as one.
  An item that is running when the limit hits may finish; don't start a new one.
- **Wall-clock time** reaches the budget (default 3 h).
- **Bugs filed** reach the budget (default 10). Filing costs the most context.
- **Context compaction:** if the conversation was summarized at any point, finish the current item and
  close immediately.
Before each new item, state the budget in one line (e.g. "Budget: 2/4 items, 1h40/3h, 6/10 bugs").
Keep the main context light (see Context economy): every work item runs in its own subagent, and the main
session reads only the short report and the totals in the result files. Run at most
`<config: agents.max_parallel>` agents in parallel, and only one browser agent at a time if browser
selection is shared.
When closing because of the budget: finish step 5, write a clear "Next session starts with" list, then
tell the user to run `/clear` and then `/qa-session` for a fresh session.

## 5. Close: review and log
- Self-review: any Fail without a screenshot or a bug? Any tracker bug missing from the ledger? Any plan
  status left stale? Fix them.
- Update the plan statuses and the backlog. Rebuild the test-case index (`<config: test_cases.commands.index>`).
  Commit `<config: test_cases.path>` and the state files locally on `<config: test_cases.branch>` with
  `<config: test_cases.commit_message>`. Push only if `auto_push` is on; otherwise list the commits for the user.
- Append to `<config: files.session_log>`:
  ```
  ## <date>: <one-line theme>
  - Builds: <repo> <sha> · <repo> <sha> …   (the origin/<branch> shas compared up to, used as next baseline)
  - Docs: <planning repo> <sha>             (the sha compared up to, used as next baseline)
  - Changes: new n / changed n / removed n → cases added n / updated n / retired n (impact file path)
  - Done: <work items>  ·  Results: pass n / fail n / blocked n
  - Bugs: filed <keys> · closed <keys> · reopened <keys>
  - Plan changes: <summary or none>
  - Blockers / questions for the user or product owner
  - Next session starts with: <items>
  ```
- **Keep the state files small.** If `<config: files.session_log>` holds more than 5 entries, move the older
  ones (oldest first, unchanged) to `<name>-ARCHIVE.md` next to it. Do the same for rows of the plan's
  **Plan changes** table beyond the latest 20, and for closed ledger rows older than 30 days. Every
  session reads these files; the archives are only read on request.
- Reply to the user with the same summary (short) and links to new bugs.
