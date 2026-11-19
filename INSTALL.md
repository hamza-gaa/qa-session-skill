# Installing qa-session

Thanks for buying qa-session. This guide covers installing from the zip in your purchase email.

## Requirements

- [Claude Code](https://claude.com/claude-code), signed in and working.
- A test environment you're allowed to test (staging / UAT). qa-session never tests production.
- Recommended: local clones of your app repos, so it can see what was deployed since the last session.
- For browser test runs: [Claude in Chrome](https://claude.com/chrome) or the Playwright MCP.
- Optional: a bug tracker. Jira (Atlassian MCP), GitHub Issues (`gh` CLI) or Linear. Without one, bug
  drafts stay in the run files.
- `unzip` (or your OS's built-in zip extractor).

## Install

Unzip the download into its own folder:

```bash
unzip qa-session-v1.0.0.zip -d qa-session-v1.0.0
```

You get:

```text
qa-session-v1.0.0/
├── qa-session/        ← the skill folder (this is what you install)
│   └── SKILL.md
├── LICENSE
├── INSTALL.md
├── CHANGELOG.md
└── README.md
```

Copy the inner `qa-session` folder into a skills directory. The folder must be named `qa-session` and
`SKILL.md` must sit directly inside it.

**For one project only:**

```bash
mkdir -p <your-project>/.claude/skills
cp -r qa-session-v1.0.0/qa-session <your-project>/.claude/skills/qa-session
```

**For every project on your machine:**

```bash
mkdir -p ~/.claude/skills
cp -r qa-session-v1.0.0/qa-session ~/.claude/skills/qa-session
```

Check: `<skills dir>/qa-session/SKILL.md` should exist. If both a project copy and a global copy exist,
the project copy wins.

On Windows, the global folder is `%USERPROFILE%\.claude\skills\qa-session`.

> One license covers one person. Don't commit the skill to a repository that other people can access
> (see LICENSE).

## First run and auto-config

1. Restart Claude Code (or start a new session) in your project.
2. Type `/qa-session`.
3. If `<your-project>/.claude/qa-session.config.yaml` doesn't exist, the skill copies its config template
   there, fills in what it can learn from your project (README, CLAUDE.md, repo layout) and asks you only
   for what it can't find, usually the bug-tracker project and the test environment URL.
4. It then creates the state files (`qa/QA-PLAN.md`, `qa/SESSION-LOG.md`, and so on) from its templates.
   The first session usually covers environment checks, sign-in for every role and a smoke test.

Prefer to configure by hand? Copy `qa-session/qa-session.config.yaml` to
`<your-project>/.claude/qa-session.config.yaml` and fill it in before the first run. See the README's
"Configure" section for every option.

Keep passwords only in the file set as `environment.credentials_file`, and add it to `.gitignore`.

## Updating to a new version

Your data does **not** live in the skill folder, so replacing the skill folder is safe:

| What | Where | Touched by an update? |
|---|---|---|
| Your config | `<your-project>/.claude/qa-session.config.yaml` | No |
| Your state files (plan, log, ledger, runs) | `<your-project>/qa/` (or the paths in your config) | No |
| The skill itself | `<skills dir>/qa-session/` | Yes, replaced |

Steps:

1. Read `CHANGELOG.md` in the new zip for new or changed config keys.
2. If you edited any file inside the installed `qa-session/` folder, back it up first; those edits will be
   overwritten.
3. Unzip the new version (`unzip qa-session-v<NEW>.zip -d qa-session-v<NEW>`), then replace the folder (example for a global install; use your project's `.claude/skills` for a project
   install):

   ```bash
   rm -rf ~/.claude/skills/qa-session
   cp -r qa-session-v<NEW>/qa-session ~/.claude/skills/qa-session
   ```

4. If the changelog lists new config keys, compare your config with the new template
   (`~/.claude/skills/qa-session/qa-session.config.yaml`) and copy over the keys you want. Missing keys
   are treated as off, so your existing config keeps working.
5. Start a new Claude Code session and run `/qa-session`. It carries on from your session log.

Never copy the new template over `<your-project>/.claude/qa-session.config.yaml`, and never delete
`qa/`; that's where everything qa-session knows about your project lives.

## Keeping sessions cheap

Every turn re-reads everything already in the conversation, so the fixed context Claude Code loads before
the first turn is paid for on every turn of a session. qa-session keeps its own share small (subagents per
work item, text checks before screenshots, tail-reads of state files). Two things only you can do:

- **Turn off plugins this project doesn't use.** Each enabled plugin adds its skills and MCP tools to every
  turn. In `<your-project>/.claude/settings.json`, set unused user-level plugins to `false`:

  ```json
  { "enabledPlugins": { "some-marketing-plugin@some-marketplace": false } }
  ```

  Keep your browser tool, your bug tracker's plugin and any `technique_skills` you use.
- **Start each session fresh.** Run `/clear` before `/qa-session`; the skill carries on from its state files.

## Support

Email **hamzabeznes@gmail.com** with your order number, your qa-session version (see `CHANGELOG.md`) and
what happened. Your one-time purchase includes support and every future update.
