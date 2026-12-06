# Todo Tree Action

Find TODO-style comments in pull requests with [todo-tree](https://github.com/alexandretrotel/todo-tree), then annotate them, summarize them in a PR comment, and optionally fail the build.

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
        with:
          fetch-depth: 0
      - uses: alexandretrotel/todo-tree-action@v1
        with:
          new-only: true
          fail-on-fixme: true
```

`fetch-depth: 0` is needed for `changed-only` and `new-only`. On pull requests from forks the token is read-only, so the comment is skipped with a warning.

## Inputs

| Input | Default | Description |
|-------|---------|-------------|
| `github-token` | `${{ github.token }}` | Token for PR comments |
| `version` | `latest` | todo-tree version to install |
| `path` | `.` | Root path to scan |
| `tags` | all 17 built-in tags | Comma-separated tags |
| `include-patterns` / `exclude-patterns` | | Glob lists |
| `changed-only` | `false` | Scan only files changed by the PR |
| `new-only` | `false` | Report only TODOs on lines the PR adds |
| `fail-on-todos` | `false` | Fail if any TODO is found |
| `fail-on-fixme` | `false` | Fail if a `FIXME` or `BUG` is found |
| `max-todos` | | Fail if the count exceeds this value |
| `show-annotations` | `true` | Add line annotations |
| `max-annotations` | `10` | GitHub shows at most 10 per step |
| `sarif` | `false` | Write a SARIF file |
| `job-summary` | `true` | Write a table to the job summary |
| `post-comment` | `true` | Post a PR summary comment |
| `update-comment` | `true` | Update that comment instead of posting a new one |

## Outputs

`total`, `files_count`, `has_todos`, `json` (raw todo-tree output), and `sarif-file` (when `sarif: true`).

## Code scanning

```yaml
permissions:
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

Code scanning is free for public repositories. Private repositories need GitHub Advanced Security.
