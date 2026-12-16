---
name: pr-maker
description: Generate a PR description in markdown by analyzing the branch's commits
  and changes against main. Use when the user wants to write a PR description, prepare
  a pull request, or needs a summary of their branch for review.
---

Generate a PR description for my current branch. Follow these steps:

1. **Gather the changes.** Read all commits on this branch vs main
   (`git log main..HEAD`) and the full diff (`git diff main...HEAD`). Explore
   changed files if needed to understand the intent behind the changes.

2. **Write the PR description** in markdown, ready to paste into GitHub. Keep it
   scannable — the reviewer should understand what changed and why in under a
   minute. Use this structure:

   ```markdown
   ## What

   One short paragraph: what this PR does and why. No fluff.

   ## Changes

   - Bullet per meaningful change (group related file changes into one bullet)
   - Focus on what the reviewer needs to know, not a file-by-file changelog
   - Call out anything non-obvious or risky

   ## How to test

   Steps or commands to verify this works. Be specific enough that
   someone unfamiliar can follow them.
   ```

   Skip "How to test" only if the changes are purely non-functional (docs, config).

3. **Show me the output** as a raw markdown code block so I can copy-paste it
   directly into GitHub.
