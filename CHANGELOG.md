# Changelog

All notable changes to qa-session are listed here. Versions follow [Semantic Versioning](https://semver.org/).

## 1.1.0 (2026-11-19)

Cuts the token cost of a session. Measured on a real project, a session averaged 166 turns at ~200k tokens of
context per turn, mostly screenshots and whole-file reads that stayed in context for the rest of the session.

### Changed

- **Every work item runs in a fresh subagent** (change impact, design, suite run, retest batch); the main
  session only coordinates and reads a report of at most 15 lines. `agents.executor` / `agents.analyst`
  empty now means a `general-purpose` subagent instead of the main session. Set `executor: main` for the old
  behaviour.
- **Text before screenshots:** browser results are checked with `find`, `read_page`, `get_page_text` or a
  JSON-returning script; screenshots are kept for failures, visual/RTL checks and bug evidence.
- **Targeted reads:** only the last 2 session-log entries and the open ledger rows are read at orient; the
  environment file is read by the work item that needs it; the config is read once.
- **State files stay small:** at close, session-log entries beyond the latest 5, plan changes beyond the
  latest 20 and closed ledger rows older than 30 days move to `*-ARCHIVE.md` files.
- **Leaner tracker calls:** Jira searches request only the fields used, with a result limit.
- **Fewer turns:** steps are batched into `browser_batch` calls and status updates are flushed per role group.
- INSTALL.md: new "Keeping sessions cheap" section (disable unused plugins per project, `/clear` between
  sessions).

## 1.0.0 (2026-11-14)

First commercial release. Sold as a one-time purchase with lifetime updates.

### Features

- **One-command QA session:** `/qa-session` runs a full manual-QA session from start to finish
  (orient, sync, change impact, plan revision, autonomous work, close and log), then stops cleanly so the
  next session carries on where it left off.
- **Manual start only:** `disable-model-invocation: true`, so Claude never starts a session by itself.
- **Change impact by sha:** fetches the app repos read-only, reads the real diffs since the last recorded
  sha, sorts each change as new / changed / removed / fix / no user impact, and decides which test cases to
  add, update or retire.
- **Spec and build tracking:** diffs spec folders and an optional planning repo. Cases for unshipped spec
  changes are marked `awaiting build`; code with no spec raises a product question instead of a bug.
- **Test design:** coverage review and gap list per module (negatives, permissions via URL and API, data
  isolation, boundaries, empty states, localisation), then new cases using your ID convention.
- **Browser test runs** with Claude in Chrome or the Playwright MCP, one browser profile per role, plus
  time-boxed exploratory charters.
- **Bug filing and retests** in Jira, GitHub Issues or Linear (or drafts only with `type: none`):
  screenshots, duplicate check, bug ledger, and close or reopen after retest.
- **Session budget:** default 4 work items, 3 hours or 10 bugs filed, whichever comes first.
- **State in plain Markdown:** master plan, session log, backlog, environment notes, bug ledger and run
  folders, created from templates on the first run.
- **Single config file** (`.claude/qa-session.config.yaml`), auto-created and filled on the first run.
- **Customisable:** swap built-in procedures for your own skills or subagents, add technique skills,
  your own bug template, focus checks, budget and hard rules.
- **Safety rules:** tests only in the configured environment, never touches the app repos, commits
  locally (pushes only with `auto_push: true`), prefixes all test data, keeps passwords in one
  git-ignored credentials file.
- **Test case formats:** xlsx, Markdown, CSV or a test-management tool, with optional helper commands.
