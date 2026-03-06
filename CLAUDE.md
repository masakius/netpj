# CLAUDE.md — AI Assistant Guide for `netpj`

> This file provides context, conventions, and instructions for AI assistants (e.g., Claude Code) working in this repository. Keep it up to date as the project evolves.

---

## Repository Status

**Current state:** Newly initialized repository — no source files exist yet.

Branches:
- `master` — primary branch (1 commit: initial CLAUDE.md)
- `claude/claude-md-mmekvn5ew5548p6z-dtTH1` — active AI dev branch

This file will be updated as the project takes shape. Until then, it documents intended conventions and workflows to follow from the start.

---

## Repository Overview

| Field        | Value                                      |
|--------------|--------------------------------------------|
| Repo name    | `netpj`                                    |
| Remote       | `http://local_proxy@127.0.0.1:23707/git/masakius/netpj` |
| Primary branch | `master`                                |
| Dev branch pattern | `claude/<description>-<session-id>` |

---

## Git Workflow

### Branch Naming

- AI-generated branches: `claude/<short-description>-<session-id>`
- Feature branches: `feature/<short-description>`
- Bug fix branches: `fix/<short-description>`
- Never push directly to `master` without a PR review.

### Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <short description>

[optional body]
```

**Types:** `feat`, `fix`, `docs`, `refactor`, `test`, `chore`, `ci`

Examples:
```
feat(auth): add JWT login endpoint
fix(api): handle null user response
docs: update CLAUDE.md with workflow details
```

### Push Instructions

Always push with tracking:

```bash
git push -u origin <branch-name>
```

If push fails due to network errors, retry with exponential backoff:
- Wait 2s → retry
- Wait 4s → retry
- Wait 8s → retry
- Wait 16s → retry

---

## Development Conventions

### General Rules

1. **Read before editing** — always read a file before modifying it.
2. **Minimal changes** — only change what is necessary for the task.
3. **No premature abstractions** — don't create helpers for one-off operations.
4. **No unnecessary files** — prefer editing existing files over creating new ones.
5. **No backwards-compat hacks** — remove dead code outright rather than wrapping it.
6. **Security first** — avoid command injection, XSS, SQL injection, and other OWASP Top 10 vulnerabilities.

### Code Style

- Use the project's linter and formatter if configured (e.g., ESLint + Prettier, Black, gofmt, rustfmt).
- Match the existing indentation style (tabs vs spaces) of each file.
- Do not add docstrings, comments, or type annotations to code you did not change.
- Only add inline comments where the logic is non-obvious.

### Testing

- Write tests for new behavior; do not write tests for trivial getters/setters.
- Run the full test suite before committing.
- Do not skip or disable tests without documenting the reason.

---

## Working with AI Assistants

### What to do

- Update this file when new frameworks, patterns, or workflows are introduced.
- Use `TodoWrite` to plan and track multi-step tasks.
- Commit and push work when a task is complete.

### What NOT to do

- Do not force-push to `master` or shared branches.
- Do not skip pre-commit hooks (`--no-verify`).
- Do not commit secrets, credentials, or `.env` files.
- Do not add features, refactors, or "improvements" beyond what was explicitly requested.
- Do not generate or guess external URLs.

### Risky actions requiring user confirmation

Before executing any of the following, confirm with the user:
- Deleting files, branches, or database tables
- Force-pushing (`git push --force`)
- `git reset --hard`
- Modifying CI/CD pipelines
- Posting to external services (PRs, Slack, email)
- Dropping or modifying shared infrastructure

---

## Project Structure (to be filled in)

```
netpj/
├── CLAUDE.md          ← This file
├── README.md          ← (to be created)
├── .gitignore         ← (to be created)
└── ...                ← Source directories to be documented here
```

Update this section as the project grows.

---

## Environment & Configuration

- Document required environment variables here as they are introduced.
- Never commit `.env` files; commit `.env.example` instead.

---

## CI/CD

- Document CI/CD workflows here once they are configured (e.g., GitHub Actions, CircleCI).
- Typical checks: lint → test → build → deploy.

---

## Updating This File

This file should be updated whenever:
- A new major dependency or framework is added.
- The test or build workflow changes.
- New coding conventions are adopted.
- The directory structure significantly changes.

Last updated: 2026-03-06
