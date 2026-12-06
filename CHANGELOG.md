# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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
