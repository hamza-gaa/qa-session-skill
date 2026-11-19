# Procedure: retest fixed bugs

Loaded by `/qa-session` for a retest work item (the first item after the change work items from the
impact list, when bugs wait for QA). Input: given
bug keys, or every bug in the ready-for-test status. Every `<config: …>` value comes from the project's
qa-session config.

1. **Collect the bugs:** the given keys, or all bugs in `<config: bug_tracker.project>` with status
   `<config: bug_tracker.statuses.ready_for_test>` (and `parent = <config: bug_tracker.parent>` if set), highest priority first. Jira JQL:
   `project = <project> AND issuetype = <issue_type> AND status = "<ready_for_test>" ORDER BY priority DESC, updated ASC`,
   asking only for the fields `key, summary, status, priority, updated`.
   Also check `<config: files.bug_ledger>` for bugs whose tracker status changed, and update the ledger.
2. For each bug, read the full issue and its comments, and download its screenshots if you need them to
   understand the scenario. Find its test case through the ledger's "Test case" column, then read the case.
3. **Is the fix deployed?** For the likely repos in `<config: repos>`: `git -C <path> fetch origin`, then
   `git -C <path> log origin/<branch> --oneline --since=<bug created> | grep -i <KEY>` (never pull or checkout).
   Note the commit. If no commit is found, still retest, but say so in the comment (the fix may not
   mention the key).
4. Group the bugs by role and switch browser profiles; log in or switch users with `<config: skills.login>`
   (test environment only).
5. Retest each bug with its original steps **plus** the related test cases in the same area (a quick
   regression: same screen, and other roles that see the same data). Check outcomes as text first
   (`find`, `read_page`, `get_page_text`, a `javascript_tool` call returning JSON); save a screenshot of the result to
   `<config: files.runs_dir>/<today>-retest/screenshots/<KEY>.png` and record the results in
   `<config: files.runs_dir>/<today>-retest/results.md`.
6. Apply the verdicts in the tracker without asking:
   - **Passed:** comment `Retested on <env> <date>, build <sha>: PASSED. <what was checked>` with the
     screenshot, then move it to `<config: bug_tracker.statuses.done>`.
   - **Failed:** comment `Retested on <env> <date>, build <sha>: FAILED. Steps / Actual / Expected` with the
     screenshot, then move it back to `<config: bug_tracker.statuses.todo>` (reopen).
   - **Different problem found:** keep the original bug's verdict separate. File the new problem with
     `procedures/bug.md` and link the two issues ("relates to").
7. Update `<config: files.bug_ledger>` (tracker status, last retest, result) and the case Status
   (`passed <date> on <env> (<KEY> fixed)` or `failed <date> on <env> - <KEY>`). Rebuild the index. Commit
   the test cases locally; push only if `<config: test_cases.auto_push>` is true, otherwise ask the user first.
8. Report back with a table (key, verdict, new status) and nothing more; details stay in `results.md`.
