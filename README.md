# Todo Tree Action

Comment on pull requests with the TODO-style comments they add, using [todo-tree](https://github.com/alexandretrotel/todo-tree).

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
      - uses: alexandretrotel/todo-tree-action@v3
        with:
          fail-on: FIXME,BUG
```

The action keeps one PR comment up to date with the TODOs on lines the pull request adds. The comment is created only once there is something to report. The base branch is fetched by the action, so the default shallow checkout works. On pull requests from forks the token is read-only, so the comment is skipped with a warning. On other events (`push`, `schedule`, ...) the whole repository is scanned and no comment is posted.

Tags, include and exclude patterns are read from the repository's `.todorc.json`.

## Inputs

| Input | Default | Description |
|-------|---------|-------------|
| `fail-on` | | Tags that fail the job when found, e.g. `FIXME,BUG` |
| `sarif` | `false` | Write a SARIF file (see the `sarif-file` output) |
| `github-token` | `${{ github.token }}` | Token for the PR comment |

## Code scanning

```yaml
permissions:
  contents: read
  pull-requests: write
  security-events: write

steps:
  - uses: actions/checkout@v7
  - id: todos
    uses: alexandretrotel/todo-tree-action@v3
    with:
      sarif: true
  - uses: github/codeql-action/upload-sarif@v4
    with:
      sarif_file: ${{ steps.todos.outputs.sarif-file }}
      category: todo-tree
```

Code scanning is free for public repositories. Private repositories need GitHub Advanced Security.

Upgrading? See the [changelog](CHANGELOG.md).
