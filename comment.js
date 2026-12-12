module.exports = async ({ github, context, core }, jsonFile) => {
  const todos = JSON.parse(require('fs').readFileSync(jsonFile, 'utf8'));
  const marker = '<!-- todo-tree-action -->';
  const sha = context.payload.pull_request.head.sha;
  const cell = (value) => String(value)
    .replace(/\r?\n/g, ' ')
    .replace(/\|/g, '\\|')
    .replace(/@(?=[\w-])/g, '@\u200b');
  const priority = { FIXME: 0, BUG: 0, ERROR: 0, HACK: 1, WARN: 1, WARNING: 1, FIX: 1, NOTE: 3, XXX: 3, INFO: 3, DOCS: 3, PERF: 3, TEST: 3, IDEA: 3 };
  const rank = (tag) => priority[tag.toUpperCase()] ?? 2;
  const items = todos.files
    .flatMap(file => file.items.map(item => ({ ...item, path: file.path })))
    .sort((a, b) => rank(a.tag) - rank(b.tag));

  let body = '## Todo Tree\n\n';
  if (items.length > 0) {
    body += `**${items.length}** TODO(s) added in this pull request\n\n`;
    body += '| Tag | Location | Message |\n|---|---|---|\n';
    for (const item of items) {
      const link = `https://github.com/${context.repo.owner}/${context.repo.repo}/blob/${sha}/${encodeURI(item.path)}#L${item.line}`;
      body += `| \`${item.tag}\` | [\`${cell(item.path)}:${item.line}\`](${link}) | ${cell(item.message)} |\n`;
    }
  } else {
    body += 'No TODOs added in this pull request.\n';
  }
  body += `\n<sub>Updated for ${sha.slice(0, 7)} · [todo-tree](https://github.com/alexandretrotel/todo-tree)</sub>\n${marker}`;

  const repo = { ...context.repo, issue_number: context.issue.number };
  try {
    const comments = await github.paginate(github.rest.issues.listComments, { ...repo, per_page: 100 });
    const existing = comments.find(c => c.body?.includes(marker));
    if (existing) {
      await github.rest.issues.updateComment({ ...context.repo, comment_id: existing.id, body });
    } else if (items.length > 0) {
      await github.rest.issues.createComment({ ...repo, body });
    }
  } catch (error) {
    if (error.status !== 403) throw error;
    core.warning('Could not post the PR comment: the token is read-only (expected on pull requests from forks).');
  }
};
