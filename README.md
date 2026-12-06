# Todo Tree Action

Report the TODO-style comments a pull request adds, using [todo-tree](https://github.com/alexandretrotel/todo-tree): line annotations, one PR comment kept up to date, a job summary, and optional SARIF and build failures.

## Usage

```yaml
on: pull_request

permissions:
  contents: read
  pull-requests: write

jobs:
  todos:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: alexandretrotel/todo-tree-action@v2
        with:
          fail-on: FIXME,BUG
```

By default only TODOs on lines the pull request adds are reported, and the PR comment is created only once there is something to report. The action fetches the base branch history itself, so the default shallow checkout works. On other events (`push`, `schedule`, ...) the whole repository is scanned. On pull requests from forks the token is read-only, so the comment is skipped with a warning.

Tags, include and exclude patterns are read from the repository's `.todorc` when the inputs are empty.

## Inputs

| Input | Default | Description |
|-------|---------|-------------|
| `scope` | `new` | On pull requests: `new` (added lines), `changed` (touched files) or `all` |
| `path` | `.` | File or directory to scan |
| `tags` | `.todorc` or built-in | Comma-separated tags |
| `include` / `exclude` | | Comma-separated globs |
| `baseline` | | Saved `todo-tree scan --format json` output to ignore |
| `fail-on` | | Tags that fail the job, e.g. `FIXME,BUG` |
| `max-todos` | | Fail when more TODOs are reported (`0` = any) |
| `annotations` | `10` | Max line annotations; `0` disables them |
| `comment` | `true` | Keep one PR comment up to date |
| `job-summary` | `true` | Write the table to the job summary |
| `sarif` | `false` | Write a SARIF file |
| `version` | `latest` | todo-tree version, e.g. `3.0.0` |
| `github-token` | `${{ github.token }}` | Token for the PR comment |

## Outputs

| Output | Description |
|--------|-------------|
| `total` | Number of TODOs reported |
| `files` | Number of files with reported TODOs |
| `scope` | Scope used (`all` outside pull requests) |
| `json-file` | Path to the todo-tree JSON report |
| `sarif-file` | Path to the SARIF file, when `sarif: true` |

## Code scanning

```yaml
permissions:
  contents: read
  pull-requests: write
  security-events: write

steps:
  - uses: actions/checkout@v7
  - id: todos
    uses: alexandretrotel/todo-tree-action@v2
    with:
      sarif: true
  - uses: github/codeql-action/upload-sarif@v4
    with:
      sarif_file: ${{ steps.todos.outputs.sarif-file }}
      category: todo-tree
```

Code scanning is free for public repositories. Private repositories need GitHub Advanced Security.

Upgrading from v1? See the [changelog](CHANGELOG.md).
