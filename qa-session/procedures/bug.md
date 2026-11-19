# Procedure: file one bug

Loaded by `/qa-session` for a single finding, or by `procedures/run.md` for each new bug draft.
Every `<config: …>` value comes from the project's qa-session config. Skip it if `bug_tracker.type` is `none`;
in that case, keep the draft in the run's results and list it in the session summary.

1. **Reproduce first** if it hasn't been reproduced in this session (the role's browser profile). If it
   still doesn't reproduce after 3 tries, file it only if the user reported it (mark it Intermittent).
   Otherwise drop it and note why.
2. **Collect evidence:** a screenshot saved to `<config: files.runs_dir>/<run>/screenshots/` (or a
   `bugs/evidence/` folder next to the ledger), the failing request (method, path, status, error code,
   message), the console error, and the deployed builds (`git -C <repo> log -1 --oneline`).
3. **Duplicate check** in `<config: bug_tracker.project>` with the query in the bug template (try 2
   wordings). Ask only for `key, summary, status` and at most 10 results; open an issue in full only if
   its summary looks like a match. If an open issue already covers it, add a comment with the new evidence instead.
4. **Draft** the summary, description, severity and labels exactly as the bug template says
   (`<config: bug_tracker.bug_template>`, else `templates/bug-report.md` in this skill's folder).
   Defect or enhancement: if no document says the current behaviour is wrong, it is an enhancement
   request, not a bug.
5. **Create** the issue in the tracker:
   - Jira: create the issue with type `<config: bug_tracker.issue_type>` (or the enhancement type), the
     priority from the severity table, `<config: bug_tracker.labels>`, `parent: <config: bug_tracker.parent>`
     if set (if the tracker refuses that type under the parent, use its subtask type with a `bug` label),
     `<config: bug_tracker.needs_phone_label>` when it can only be confirmed on a phone, and `<config: bug_tracker.assignee>` if set. Then attach the screenshot.
   - GitHub / Linear: create the issue with the same title, body and labels, and attach or embed the
     screenshot.
6. **Record it:** add a row at the top of `<config: files.bug_ledger>` (Test case = the case ID), put the
   key in the run's results, and set the case Status to the failed format of
   `<config: test_cases.status_format>` with the key. In the issue description, cite the case ID and the
   file it lives in.
7. Report the key and its link (`<config: bug_tracker.site>`/browse/<KEY> for Jira).
