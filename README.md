# Todo Tree Action

GitHub Action that scans pull requests for TODO-style comments and posts a summary on the PR.

## Features

- Finds `TODO`, `FIXME`, `BUG`, and 14 other built-in tags, plus custom ones
- Can scan only changed files in the PR
- Can show only TODOs added by the PR (lines added in its diff)
- Adds GitHub annotations on matching lines and a table in the job summary
- Can write SARIF for GitHub code scanning
- Can fail the workflow based on rules (`fail-on-todos`, `fail-on-fixme`, `max-todos`)
- Keeps a single summary comment on the PR up to date
- Supports Linux and macOS (x86_64 and arm64) and Windows (x86_64)

## Quick Start

Add this workflow (for example: `.github/workflows/todo-tree.yml`):

```yaml
name: Todo Tree

on:
  pull_request:
    types: [opened, synchronize]

permissions:
  contents: read
  pull-requests: write

jobs:
  scan-todos:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
        with:
          fetch-depth: 0

      - uses: alexandretrotel/todo-tree-action@v1
        with:
          github-token: ${{ secrets.GITHUB_TOKEN }}
```

## Common Options

```yaml
- uses: alexandretrotel/todo-tree-action@v1
  with:
    github-token: ${{ secrets.GITHUB_TOKEN }}
    changed-only: true
    new-only: true
    fail-on-fixme: true
    max-todos: 10
```

## Inputs

| Input | Default | Notes |
|-------|---------|-------|
| `github-token` | `${{ github.token }}` | Token for PR comments |
| `version` | `latest` | todo-tree version to install, e.g. `1.1.1` |
| `path` | `.` | Root path to scan |
| `tags` | _(all built-in tags, see below)_ | Comma-separated tags |
| `include-patterns` | _(empty)_ | Include glob list |
| `exclude-patterns` | _(empty)_ | Exclude glob list |
| `changed-only` | `false` | Scan only changed files |
| `new-only` | `false` | Show only TODOs on lines the PR adds |
| `fail-on-todos` | `false` | Fail when any TODO exists |
| `fail-on-fixme` | `false` | Fail when `FIXME` or `BUG` exists |
| `max-todos` | _(empty)_ | Fail if count exceeds this value |
| `show-annotations` | `true` | Create GitHub annotations |
| `max-annotations` | `10` | GitHub shows at most 10 warnings per step |
| `sarif` | `false` | Also write a SARIF file (see `sarif-file` output) |
| `job-summary` | `true` | Write the TODO table to the job summary |
| `post-comment` | `true` | Post a PR summary comment |
| `update-comment` | `true` | Update the existing summary comment instead of posting a new one each run |

Default `tags` value (17 built-in tags):
`TODO`, `WIP`, `MAYBE`, `FIXME`, `BUG`, `ERROR`, `HACK`, `WARN`, `WARNING`, `FIX`, `NOTE`, `XXX`, `INFO`, `DOCS`, `PERF`, `TEST`, `IDEA`

## Outputs

- `total`: Total TODO count
- `files_count`: Number of files with TODOs
- `has_todos`: `true` when at least one TODO was found
- `json`: Full JSON output from `todo-tree`
- `sarif-file`: Path to the SARIF file, when `sarif` is enabled

## Code Scanning

With `sarif: true`, upload the file to show TODOs in the Security tab and inline on PRs (free for public repositories; private ones need GitHub Advanced Security):

```yaml
permissions:
  contents: read
  security-events: write

steps:
  - uses: actions/checkout@v7
  - id: todos
    uses: alexandretrotel/todo-tree-action@v1
    with:
      sarif: true
      post-comment: false
  - uses: github/codeql-action/upload-sarif@v4
    with:
      sarif_file: ${{ steps.todos.outputs.sarif-file }}
      category: todo-tree
```

## Comment Format

The PR comment groups items in a single table, sorted by priority, with an alert banner and clickable file links:

```markdown
## Todo Tree Summary

> [!WARNING]
> Found **12** TODO(s) across **5** file(s) — **2 Critical**

### Details

| Priority | Tag | Location | Message |
|---|---|---|---|
| 🔴 Critical | `FIXME` | [`src/auth.rs:42`](https://github.com/owner/repo/blob/sha/src/auth.rs#L42) | Handle token refresh |
| 🟠 High | `HACK` | [`src/db.rs:88`](https://github.com/owner/repo/blob/sha/src/db.rs#L88) | Replace with proper migration |
| 🟡 Medium | `TODO` | [`src/api.rs:15`](https://github.com/owner/repo/blob/sha/src/api.rs#L15) | Implement error handling |

<sub>Last updated Aug 11, 2026, 00:00 UTC · [todo-tree](https://github.com/alexandretrotel/todo-tree)</sub>
```

## Requirements

- Use `actions/checkout` with `fetch-depth: 0` when using `changed-only` or `new-only`
- `new-only` and `sarif` need todo-tree 2.0.0 or later (the default `version: latest` is fine)
- Grant `pull-requests: write` permission to post PR comments. On pull requests from forks the token is read-only, so the comment is skipped with a warning

## Development

Shell scripts are checked in CI with [ShellCheck](https://www.shellcheck.net/) and [shfmt](https://github.com/mvdan/sh). Run them locally with:

```bash
shellcheck entrypoint.sh src/*.sh
shfmt --diff entrypoint.sh src/
```
