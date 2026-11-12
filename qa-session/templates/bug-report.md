# Bug Report Template ({{PROJECT}})

Copy to the path in `bug_tracker.bug_template` and adapt it to the team's own format.

## Summary line
`Issue | <Role> | <Module> | <What is wrong, in plain words>`
e.g. `Issue | Teacher | Assignments | Update button stays disabled after changing the due date`
Enhancements (not a defect against a spec): `Enhancement | <Role> | <Module> | …`, filed as an
enhancement/request type, not Bug.

## Description (markdown)
```
<One paragraph: what is broken and why it matters to the user.>

**Test case:** <case ID> (<suite file>)   — or "Exploratory"
**Environment:** <env> · role <Role> (<username>) · <browser> · build: <repo@commit, …>

## Preconditions
- …

## Steps to Reproduce
1. Log in as <Role>.
2. …

## Actual Result
…

## Expected Result
… (cite the source: `<spec file> §x.y`)

## Evidence
- Screenshot: attached (<file name>)
- Failing request: `<METHOD> <path>` → `<status>` · error code `<code>` · message "<message>"
- Console errors: `<first relevant line>`
- Reproducible: Always / Intermittent (n of m tries)
```

## Fields
| Field | Value |
|---|---|
| Project | from config `bug_tracker.project` |
| Issue type | Bug (defect) / enhancement type |
| Priority | from the severity table below |
| Parent (epic) | config `bug_tracker.parent`, if set |
| Labels | config `bug_tracker.labels`, plus the environment name and the module in lowercase |
| Assignee | config `bug_tracker.assignee`, or empty (team triages) |
| Attachment | the failure screenshot(s) |

## Severity → priority
| Severity | Meaning | Priority |
|---|---|---|
| S1 Blocker | Login broken, data loss, another account's/tenant's data shown, security or permission bypass, crash on a core flow with no workaround | Highest |
| S2 Critical | A core feature does not work and there is no reasonable workaround | High |
| S3 Major | Feature works partly or gives a wrong result, with a workaround; wrong validation; wrong data in a secondary view | Medium |
| S4 Minor | Cosmetic, layout, wording, translation; no functional impact | Low |

## Before filing: duplicate check
Jira JQL: `project = <PROJECT> AND issuetype in (Bug, <enhancement type>) AND statusCategory != Done AND text ~ "<2-3 key words>"`
GitHub: `gh issue list --state open --search "<2-3 key words>"`
If a match exists, add a comment with the new evidence instead of filing a new bug.
