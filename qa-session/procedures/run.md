# Procedure: run tests in the browser

Loaded by `/qa-session` for an execution work item (a suite, a module, a list of case IDs, or
`explore <area>`). Every `<config: …>` value comes from the project's qa-session config.

## 1. Prepare
- If `<config: test_cases.repo>` is set: `git -C <repo> pull --ff-only`.
- Load the cases (`<config: test_cases.commands.list>` with `--unrun` / `--failed` if supported, or read the
  suite files directly) and the full text of each case to run. Read the suite's setup notes if it has any.
  Settle cases whose Notes start with `CONFLICT:` or `CHECK:` first: ask the product owner, or mark them
  Blocked.
- For `explore <area>`: write a short charter first (mission, areas, risks, 30–45 min time box; technique in
  `<config: technique_skills.exploratory>`), and log what was tried.
- Read `<config: files.environment>`. If a needed URL or account is `TODO`, stop and ask the user for it.
- Deployed builds: for each repo in `<config: repos>`, `git -C <path> fetch origin`, then
  `git -C <path> log -1 --oneline origin/<branch>` (never pull or checkout). Put them in the run header.
- If `<config: test_cases.commands.start_run>` is set, run it first: results go into a run copy of the
  workbook, never into the template.
- Create `<config: files.runs_dir>/<today>-<suite>/results.md` from `templates/test-run.md` (this skill's
  folder) and a `screenshots/` folder next to it.

## 2. Order the run
Group the cases **by role** (Preconditions start with `Role:`). Order them so data created early is reused
later; a setup "run order" goes first. No approval is needed to change data in the test environment.

## 3. Execute, one role group at a time
- Switch to the role's browser profile (`<config: browser.profiles>`; device IDs are in the environment
  file). Confirm the logged-in user and role in the UI before starting. If the profile is logged out or
  needs another user, use `<config: skills.login>` (inline: the steps in the environment file, credentials
  from `<config: environment.credentials_file>`, typed only into the test environment's login form).
- Use `<config: browser.tool>`: your own tab, follow the steps literally, compare with every Expected
  result. **Check results as text** (`find`, `read_page`, `get_page_text`, or one `javascript_tool` call
  that returns compact JSON for all of a case's expectations). Screenshot only for a Fail, a visual or
  layout/RTL expectation, or when text can't tell you what's on screen. Chain a case's steps into as few
  `browser_batch` calls as you can. Batches of more than about 8 cases in one role may go to `<config: agents.executor>` if set
  (one at a time if `browser.shared_selection` is true). Pass it the full case text, setup notes, URLs,
  the run folder and the role/profile.
- On a failure: save a screenshot to `screenshots/<case-id>.png`. Capture the failing request (method,
  path, status, error code, message) and console errors. Retry once to tell Always from Intermittent.
  Continue with the next case, and mark cases that depend on the failed one **Blocked**.
- Notifications: test them in the browser as `<config: browser>` describes (permission granted, tab in the
  background, desktop notification / page ring). Only a case that truly needs a phone is Blocked with
  `needs a real phone`; if it hides a defect, file it with `<config: bug_tracker.needs_phone_label>`.
- Note anything wrong outside the steps (layout, wrong text, slow page) as an extra finding.
- Name everything you create with `<config: environment.data_prefix>` and list it in the results.
- **After every case:** add a row to `results.md` **and** set the case Status (if the status command
  takes several cases, flush a role group's statuses in one call; never let more than 5 cases go unsaved) in the format
  `<config: test_cases.status_format>` (`<config: test_cases.commands.status>`, or edit the file).
  Use `draft` in place of a bug key until the bug is filed.
- Browser dialogs (alert/confirm) block browser automation: warn before clicking something that opens one.

## 4. Bugs
- For each Fail, write a draft under "Bug drafts" in `results.md` from the bug template
  (`<config: bug_tracker.bug_template>`, else `templates/bug-report.md` in this skill's folder). Cite the
  case ID.
- Check the tracker for duplicates (query in the template). Mark each draft **new** or
  **duplicate of <KEY>**.
- File every new draft with `procedures/bug.md` (or `<config: skills.bug>` if set) without asking. Then
  replace `draft` in the case Status with the key. For a duplicate, add the new evidence as a comment on
  the existing issue. A finding you aren't sure is a bug (the doc is silent or ambiguous) goes under
  "Questions for the product owner".

## 5. Close the run
- Write the totals in `results.md`. Rebuild the index (`<config: test_cases.commands.index>`). Tick the
  covered items in `<config: files.backlog>`.
- Commit `<config: test_cases.path>` and the qa files locally with `<config: test_cases.commit_message>`.
  Push only if `<config: test_cases.auto_push>` is true; otherwise list the commits for the user to push.
- Report back in at most 15 lines: totals, bugs filed (keys), failed and blocked case IDs with one-line
  reasons, product questions. Details stay in `results.md`.
