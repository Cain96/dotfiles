---
name: gh-attach
description: >-
  Upload images and videos to GitHub issues, PRs, and comments using the gh CLI
  `--attach` flag. Use when posting screenshots, videos (before/after, repro,
  UI changes), or any visual assets to a PR body, issue, or comment from the CLI;
  when an agent needs to attach a local image or video to a GitHub PR or issue.
allowed-tools: ['Bash', 'Read']
---

# GitHub CLI File Attachment

Attach images and videos to GitHub issues, PRs, and comments using `gh --attach`.

## When to Use

Posting screenshots or videos (before/after, reproduction, UI changes) to a PR body, issue, or comment; attaching local images or videos to GitHub issues or PRs from the CLI.

## Prerequisites

Requires `gh >= 2.99.0`. Push access to the repository. Images and videos only (max 50 files per command). GitHub.com and GitHub Enterprise Cloud only.

If unsure how to use it, read the help first instead of guessing:

```bash
gh issue comment --help
gh pr create --help
```

Official documentation: https://gh.io/gh-attach

## Supported Commands

`gh issue create`, `gh issue edit`, `gh issue comment`, `gh pr create`, `gh pr edit`, `gh pr comment`

## Basic Usage

```bash
gh issue comment 123 --attach ./screenshot.png
gh pr create --title "Add UI" --body "..." --attach ./before.png --attach ./after.png
```

Alt text via `#` separator:

```bash
gh pr comment 456 --attach './error.png#エラー状態'
```

If the body Markdown already references a local path like `![alt](./file.png)` and the same file is passed with `--attach`, gh rewrites that reference to the uploaded URL.

## Video Player Rendering

Put `![](./demo.mp4)` alone in its own paragraph to render as a player. Inside a sentence it renders as a link.

## Converting Images to HTML

Images must be converted to HTML `<img>` tags if you want to control width or other attributes:

1. Fetch the posted body:
   ```bash
   gh issue view <n> --json body -q .body > body.txt
   gh pr view <n> --json body -q .body > body.txt
   # For comments:
   gh api repos/<owner>/<repo>/issues/<n>/comments | jq -r '.[].body' > body.txt
   ```

2. Replace `![alt](https://...)` with `<img src="https://..." width="W" alt="alt">`. Ask the user for width if not specified.

3. Update the content:
   ```bash
   gh issue edit <n> --body-file body.txt
   gh pr edit <n> --body-file body.txt
   # For the latest comment:
   gh issue comment <n> --edit-last --body-file body.txt
   gh pr comment <n> --edit-last --body-file body.txt
   ```

Do not convert videos. Only convert images.

## Examples

```bash
# Post a screenshot
gh issue comment 789 --attach './repro.png#Application crash on startup'

# Add video demo
gh pr comment 123 --attach './demo.mp4'
```

Creating/editing issues, PRs, and comments is an external write. Only do it when the user explicitly asks.
