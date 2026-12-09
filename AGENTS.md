# AGENTS.md

## Rules

- Always create a new `git worktree` under `./.claude/worktrees`
- Run `pre-commit` as the hook
- When creating a PR, use pull-request-template
- Describe the context in the body of the PR, not in the comments.
- Write a code comment only when the code has a special effect, behaves differently from the default, or works around an issue specific to this project or environment.
  Explain the behavior and the background of a change in the PR body, not in code comments.
