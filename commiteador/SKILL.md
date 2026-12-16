---
name: commiteador
description: Review uncommitted changes and suggest a commit message in conventional
  commit format. Use when the user wants to commit, write a commit message, or asks
  to review what they've changed before committing.
---

Review my uncommitted changes and suggest a commit message.

1. **Get the changes.** Run `git diff` (unstaged) and `git diff --staged` (staged)
   to see everything pending. Also check `git status` for new untracked files.

2. **Analyze the changes.** Understand what was modified and why — read surrounding
   code if needed to grasp the intent behind the changes.

3. **Suggest a commit message** in this format:

   ```
   action(scope): short title

   - bullet summarizing change 1
   - bullet summarizing change 2
   - ...
   ```

   **action**: feat, fix, refactor, style, docs, test, chore, perf, ci, build
   **scope**: the module, component, or area affected (e.g. auth, api, editor)
   **title**: imperative, lowercase, no period, under 60 chars
   **bullets**: concise, each one a distinct change — not a restatement of the title

4. **Show me the suggestion.** If the changes are large or touch multiple concerns,
   suggest splitting into multiple commits and show each one.

5. **Commit once I approve.** Stage the relevant files and commit. If I ask for
   changes to the message, adjust and commit.
