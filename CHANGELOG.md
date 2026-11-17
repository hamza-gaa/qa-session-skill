# Changelog

All notable changes to qa-session are listed here. Versions follow [Semantic Versioning](https://semver.org/).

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
