# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## 4.0.0

### Breaking Changes

- The action runs todo-tree 5.0.0 (was 4.0.0). todo-tree 5 rejects old `.todorc.json` keys such as `require_colon` and `no_color`, and a comma-separated string for `tags`, `include` or `exclude`. See the [todo-tree 5.0.0 changelog](https://github.com/alexandretrotel/todo-tree/blob/main/CHANGELOG.md#todo-tree-500) to migrate your config.

### Changed

- The PR comment lists TODOs by tag priority, most urgent first (`FIXME`, `BUG`, `ERROR`, then `HACK`, `WARN`, `WARNING`, `FIX`, then `TODO` and custom tags, then `NOTE`, `XXX`, `INFO`, `DOCS`, `PERF`, `TEST`, `IDEA`). Within a priority, TODOs keep file order.

## 3.0.0

The action does one thing: keep a pull request comment listing the TODOs the pull request adds. It can also fail the job on tags and write SARIF. Everything else is a single `todo-tree` command in a `run:` step.

### Breaking Changes

| v2 | v3 |
|----|----|
| `scope: new` | always on pull requests |
| `scope: changed` / `scope: all` | removed |
| `path`, `tags`, `include`, `exclude` | `.todorc.json` |
| `baseline` | removed: only added TODOs are reported |
| `max-todos` | removed |
| `annotations`, `job-summary` | removed: see the PR comment |
| `comment: false` | run `todo-tree scan` in a `run:` step instead |
| `version` | removed: each action release pins a todo-tree version (4.0.0) |
| `total`, `files`, `scope`, `json-file` outputs | removed |

- The PR comment table has `Tag`, `Location` and `Message` columns, in file order. The priority column is gone.
- Only Linux and macOS runners are supported.

## 2.0.0

Pull requests now report only the TODOs they add, with defaults taken from todo-tree 3 and the repository's `.todorc`.

### Breaking Changes

| v1 | v2 |
|----|----|
| `new-only: true` | default (`scope: new`) |
| `changed-only: true` | `scope: changed` |
| neither | `scope: all` |
| `include-patterns` / `exclude-patterns` | `include` / `exclude` |
| `fail-on-fixme: true` | `fail-on: FIXME,BUG` |
| `fail-on-todos: true` | `max-todos: 0` |
| `show-annotations: false` | `annotations: 0` |
| `max-annotations` | `annotations` |
| `post-comment` / `update-comment` | `comment` (always updates in place) |
| `files_count` output | `files` |
| `has_todos` output | `total != '0'` |
| `json` output | `json-file` (read it with `jq`) |

- `tags` defaults to empty, so `.todorc` or todo-tree's built-in tags apply instead of a hardcoded list.
- The PR comment is only created once there is something to report; an existing comment is still updated.

### Added

- `scope` input and output.
- `baseline` input, passed to `todo-tree scan --baseline`.
- `fail-on` accepts any tags, case-insensitive.

### Changed

- `fetch-depth: 0` is no longer needed: the action fetches the base branch and unshallows the checkout itself.
- Outside pull requests the whole repository is scanned without a warning.
- With `scope: changed`, the SARIF file is limited to changed files too.
- Invalid `scope`, `annotations` or `max-todos` values fail with a clear error.
