# qa-session: an autonomous QA engineer for Claude Code

`/qa-session` is a [Claude Code](https://claude.com/claude-code) skill that runs one full manual-QA session from
start to finish, then stops cleanly so the next session can carry on where it left off.

One command makes Claude:

1. **Orient:** read the master QA plan, the last session's log, the backlog and the bug ledger.
2. **Sync:** fetch the app repos and see what was deployed since last time. Pull the shared test cases and spec
   documents, and check the bug tracker for bugs that are ready for retest.
3. **Work out the change impact:** read the real diffs (routes, components, copy, endpoints, migrations, specs)
   and sort every change as *new / changed / removed / fix / no user impact*. Then decide which test cases to
   **add, update or retire**.
4. **Revise the plan:** put change work first, then retests, then regression and the next planned items, and
   tell you in a few lines what it's about to do.
5. **Do the work on its own:** design missing test cases (equivalence classes, boundaries, negatives,
   permissions, data isolation), run suites in a real browser, file bugs with screenshots and a duplicate
   check, and retest fixed bugs (close or reopen them in the tracker).
6. **Close and log:** review its own work, update the plan, ledger and index, commit locally, and append a
   session-log entry. That entry records the exact shas it compared up to, so the next session diffs from there.

It works within a **session budget** (default: 4 work items, 3 hours or 10 bugs filed, whichever comes first).
When it hits the budget it wraps up and tells you to `/clear` and run `/qa-session` again. Everything it
knows between sessions lives in plain Markdown files in your project, not in the chat.

> It runs **only** when you type `/qa-session`. The skill sets `disable-model-invocation: true`, so Claude
> never starts a session by itself.

---

## Contents

- [Requirements](#requirements)
- [Install](#install)
- [Configure](#configure)
- [Usage](#usage)
- [What a session produces](#what-a-session-produces)
- [How it works](#how-it-works)
- [Safety rules](#safety-rules)
- [Customising](#customising)
- [FAQ](#faq)

---

## Requirements

| Need | Why | Required? |
|---|---|---|
| [Claude Code](https://claude.com/claude-code) | Runs the skill | Yes |
| A test environment you're allowed to test (staging / UAT) | All testing happens there, never in production | Yes |
| Read access to the app repos (local clones) | To see what was deployed since the last session | Recommended |
| A browser tool: [Claude in Chrome](https://claude.com/chrome) or the Playwright MCP | To run test cases in a real browser | For test runs |
| A bug tracker: Jira (Atlassian MCP), GitHub Issues (`gh` CLI) or Linear | Filing and retesting bugs | Optional (`type: none` keeps bug drafts in the run files) |
| Test cases in xlsx, Markdown, CSV or a test-management tool | What gets designed and executed | Created for you if you have none |

Optional extras: technique skills for risk-based testing, traceability, test design and exploratory testing,
and your own subagents for browser runs and test design. See [Customising](#customising).

## Install

Download the zip from your purchase email, unzip it, and copy the `qa-session` folder into a skills directory:

```bash
unzip qa-session-v1.0.0.zip -d qa-session-v1.0.0

# For one project only:
cp -r qa-session-v1.0.0/qa-session  <your-project>/.claude/skills/qa-session

# Or for every project on your machine:
cp -r qa-session-v1.0.0/qa-session  ~/.claude/skills/qa-session
```

If both copies exist, the project-level one wins. Restart Claude Code (or start a new session) and
`/qa-session` shows up in the slash-command list.

See [INSTALL.md](INSTALL.md) for full instructions, including how to update to a new version without
losing your config or state files.

## Configure

All project-specific values live in **one file**: `<your-project>/.claude/qa-session.config.yaml`.

**Easiest:** do nothing. On the first run, the skill copies the template, fills in what it can work out from
your project (README, CLAUDE.md, repo layout) and asks you only for what it can't find, usually the bug-tracker
project key and the test environment URL.

**Manual:** copy `qa-session/qa-session.config.yaml` to `<your-project>/.claude/qa-session.config.yaml` and
fill it in. Leaving a key empty or setting it to `none` turns that step off. The main sections:

| Section | What you set |
|---|---|
| `files` | Where the state files live (plan, session log, backlog, bug ledger, environment, run folders) |
| `repos` | The app repos and the branch that's deployed to your test environment (read-only) |
| `test_cases` | Format, location, ID convention, status format, optional helper commands, `auto_push` |
| `docs` | Spec and requirements folders, and an optional planning repo that's diffed every session |
| `bug_tracker` | `jira` / `github` / `linear` / `none`, project key, issue type, parent epic, labels, workflow statuses |
| `environment` | Test URLs, URLs it must **never** test, the prefix for test data, the credentials file |
| `browser` | Browser tool and one browser profile per user role |
| `skills` / `agents` | Swap a built-in procedure for your own skill or subagent |
| `focus_checks` | Negative checks for your project, added to every coverage review |
| `budget` | Default session limits |
| `rules` | Extra hard rules for your project |

A minimal example for a web app with GitHub Issues:

```yaml
project: "Acme Shop"
repos:
  - { name: web, path: ../acme-web, branch: staging }
  - { name: api, path: ../acme-api, branch: staging }
test_cases:
  format: markdown
  path: qa/cases
  id_format: "TC-<AREA>-<NNN>, never reused"
docs:
  specs: [docs/requirements]
bug_tracker:
  type: github
  project: acme/acme-web
  labels: [qa]
environment:
  name: staging
  urls: { app: https://staging.acme.test }
  never_test: [https://acme.com]
  data_prefix: "QA-<YYYYMMDD>-"
  credentials_file: qa/secrets/accounts.md   # add to .gitignore!
browser:
  tool: claude-in-chrome
  profiles: { admin: QA-Admin, customer: QA-Customer }
```

> **Credentials:** keep passwords only in `environment.credentials_file` and add it to `.gitignore`. The
> skill never writes passwords anywhere else and types them only into the test environment's sign-in form.

## Usage

```text
/qa-session                      # normal session: changes first, then retests, then the plan
/qa-session checkout             # focus on one module after the change work
/qa-session retests only         # only retest bugs that are waiting for QA
/qa-session explore payments     # include an exploratory charter on an area
```

**The first session** on a new project creates the state files from `templates/` and usually covers Phase 0:
checking the environment, signing in as every role, and a smoke test.

**Later sessions** pick up from the "Next session starts with" list in the session log. A typical loop:

```text
/qa-session      → works until the budget is reached, logs the session, tells you to clear
/clear
/qa-session      → carries on from the log, with fresh context
```

Typing `/qa-session` approves that session's testing, test-data changes in the test environment, test-doc
edits and bug-tracker work (create, comment, transition). Claude won't keep asking for confirmation. It asks
only when it's truly blocked, for example by a missing URL, a one-time code, or a product decision.

## What a session produces

With the default paths:

```text
qa/
├── QA-PLAN.md              # master plan: phases, work items, statuses, priority rule, budget, plan changes
├── SESSION-LOG.md          # one entry per session, with the baseline shas for the next diff
├── BACKLOG.md              # untested areas, known defects to file, product questions, data cleanup
├── ENVIRONMENT.md          # URLs, accounts (no passwords), browser profiles, data rules
├── bugs/BUG-LEDGER.md      # tracker key ↔ test case ↔ retest result
└── runs/
    ├── 2026-11-12-changes/impact.md        # what changed and which cases it affects
    ├── 2026-11-12-checkout/results.md      # one row per case, bug drafts, product questions
    ├── 2026-11-12-checkout/screenshots/
    └── 2026-11-12-retest/results.md
```

Each session-log entry looks like this:

```text
## 2026-11-12: checkout changes + retests
- Builds: web 3f2a1c9 · api 8b7e044
- Docs: specs a91c2d0
- Changes: new 2 / changed 3 / removed 0 → cases added 7 / updated 4 / retired 1
- Done: change impact, retest batch, checkout design, checkout run · Results: pass 31 / fail 3 / blocked 2
- Bugs: filed SHOP-412, SHOP-413 · closed SHOP-398 · reopened SHOP-401
- Next session starts with: payments suite run; product question on coupon stacking
```

## How it works

```text
qa-session/
├── SKILL.md                  # the session routine (reads every value from the config)
├── qa-session.config.yaml    # config template
├── procedures/
│   ├── run.md                # run cases or an exploratory charter in the browser
│   ├── bug.md                # reproduce, gather evidence, check for duplicates, file, record in the ledger
│   └── retest.md             # find the fix commit, retest with regression, close or reopen
└── templates/                # starting state files, the bug-report format, the test-run format
```

- **Procedures load only when needed.** `SKILL.md` reads `procedures/run.md` only when a work item is a test
  run, and so on, so they cost no context until then.
- **Changes are measured by sha, not by date.** The session log records the `origin/<branch>` sha it compared
  up to for every repo, so nothing slips through between sessions.
- **Design before running.** A module in focus gets a coverage review, a gap list (missing negatives,
  permissions via URL and API, data isolation, boundaries, empty states, localisation), new cases, a run, then
  a time-boxed exploratory charter.
- **Spec and build out of step.** Cases for a spec change whose code hasn't shipped yet are designed but
  marked `awaiting build`. Code with no spec behind it raises a question for the product owner instead of a
  bug.
- **Context stays light.** The main session only coordinates: every work item (change impact, design, a
  suite run, a retest batch) runs in a fresh subagent that replies in a few lines. Pages are checked as text,
  with screenshots kept for failures and visual checks, and growing state files are read by their tail and
  archived at close. If the conversation gets compacted, the session finishes the current
  item and closes.

## Safety rules

These always apply, on top of your project's own `rules` and `CLAUDE.md`:

- Test **only** in `environment`, never in anything listed in `environment.never_test`.
- **Never edit, pull, check out, commit or push the app repos.** It only runs `git fetch` and reads
  `origin/<branch>`, because those repos are your developers' working trees.
- Commit test cases and state files **locally**. It pushes only if `test_cases.auto_push: true`, otherwise it
  lists the commits for you to push.
- Everything it creates in the test environment carries `data_prefix`, so it's easy to find and clean up.
- Passwords stay in the credentials file and are typed only into the test environment's sign-in form.
- A Fail always comes with a screenshot and either a filed bug or a draft. A case is marked Pass or Fail only
  if it actually ran in this session.

## Customising

- **Use your own skills:** under `skills:`, replace `builtin` / `inline` with the name of an installed skill,
  for example `run: my-playwright-runner` or `login: qa-login`.
- **Subagents:** every work item runs in a subagent. By default that's a `general-purpose` one; set
  `agents.executor` (browser runs) and `agents.analyst` (test design) to the names of your own agents, or
  `executor: main` to keep runs in the main session (costs much more). `agents.max_parallel` caps how many run at once.
- **Technique skills:** `technique_skills` points to optional method guides for risk-based testing,
  traceability matrices, test design and exploratory testing. Leave them empty if you don't have them.
- **Your bug format:** set `bug_tracker.bug_template` to your team's template. The default is
  `templates/bug-report.md` (summary line, steps, actual vs expected, evidence, mapping from severity to
  priority, duplicate-check queries).
- **Budget:** change the "Session budget" table in your `QA-PLAN.md`, or `budget:` in the config.
- **Rename the command:** the command name is the folder name plus `name:` in `SKILL.md`. Rename both, and
  update the `/qa-session` mentions in `SKILL.md`.

## FAQ

**Does it need Jira?** No. Set `bug_tracker.type` to `github`, `linear` or `none`. With `none`, bug drafts
stay in the run's `results.md` and are listed in the session summary.

**I have no test cases yet.** That's fine. The first sessions design them from your specs (`docs.specs`) and
the app's behaviour, using the ID convention in `test_cases.id_format`.

**Can it test mobile apps?** It drives a desktop browser. A case that truly needs a phone is marked
`Blocked: needs a real phone`, and a suspected defect gets the `needs_phone_label` label.

**Will it push or deploy anything?** Not unless you set `test_cases.auto_push: true`, and even then it pushes
only the test-case repo, never your app repos.

**Can I stop it mid-session?** Yes. It saves progress after every work item (plan status, results, ledger), so
a session can end at any moment without losing work.

## License

Commercial license, see [LICENSE](LICENSE).
