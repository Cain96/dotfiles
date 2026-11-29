---
name: gh-attach
description: >-
  Upload images and videos to GitHub issues, PRs, and comments using the gh CLI
  `--attach` flag. Use when posting screenshots, videos (before/after, repro,
  UI changes), or any visual assets to a PR body, issue, or comment from the CLI;
  when an agent needs to attach a local image or video to a GitHub PR or issue.
  Triggered by requests to upload files to GitHub, attach images/videos to PRs/issues,
  or when working with GitHub visual assets.
user-invocable: false
allowed-tools: ['Bash', 'Read']
---

# GitHub CLI File Attachment

Attach images and videos to GitHub issues, PRs, and comments using `gh --attach`.

## When to Use

- Posting screenshots or videos (before/after, reproduction, UI changes) to a PR body, issue, or comment
- Attaching local images or videos to GitHub issues or pull requests from the CLI
- Embedding visual assets directly into GitHub content without manual upload
- Agents need to include visual documentation with GitHub issues or PRs

## Prerequisites

**Version requirement**: `gh >= 2.99.0` (released 2026-09-01)

Check your version:
```bash
gh --version
```

**Permission requirement**: Push access to the repository. Only works on GitHub.com and GitHub Enterprise Cloud.

**File type restriction**: Only image and video files are supported. For other file types, use release assets with `gh release upload`.

## Principle

If unsure how to use the flag, read the help first instead of guessing:

```bash
gh issue comment --help
gh pr create --help
gh issue create --help
gh pr edit --help
```

Official documentation: https://gh.io/gh-attach

## Supported Commands

The `--attach` flag is available on:

- `gh issue create`
- `gh issue edit`
- `gh issue comment`
- `gh pr create`
- `gh pr edit`
- `gh pr comment`

## Basic Usage

### Single File

```bash
gh issue comment 123 --attach ./screenshot.png
gh pr create --title "Add login UI" --body "New login screen" --attach ./login.png
gh pr comment 456 --attach ./demo.mp4
```

### Multiple Files

Repeat `--attach` for each file (max 50 files per command):

```bash
gh pr create --title "UI comparison" \
  --body-file body.md \
  --attach ./before.png \
  --attach ./after.png
```

The same file cannot be attached twice in one command.

### Alt Text for Images

Provide alt text with `#` separator:

```bash
gh issue comment 123 --attach './login.png#Login screen with username field'
gh pr comment 456 --attach './error.png#エラー状態'
```

- If no alt text is provided, the filename is used as the default
- Videos cannot have alt text

## Body Reference Rewriting

If the body Markdown (from `--body`, `--body-file`, stdin, or editor) already references a local path and the same file is passed with `--attach`, `gh` automatically rewrites that reference to the uploaded URL.

```bash
# body.md contains: ![Login screen](./login.png)
gh pr create --title "..." --body-file body.md --attach ./login.png
# gh uploads login.png and rewrites the reference to the uploaded URL
```

**Path resolution**:
- Paths in `--body-file` are resolved relative to that file's directory
- Falls back to the working directory if the path is not found

**Unreferenced attachments**:
- Files attached with `--attach` but not referenced in the body are appended to the end of the body in flag order

## Video Player Rendering

To render a video as an inline player (not just a link), put the video reference alone in its own paragraph:

```markdown
Here's the demo:

![](./demo.mp4)

The video shows the new feature.
```

Inside a sentence or inline, the video renders as a link.

## Converting Images to HTML

After uploading images, you must convert Markdown image syntax to HTML `<img>` tags if you want to control width or other attributes:

### Process

1. **Upload** the image with `--attach`
2. **Fetch** the posted body:
   ```bash
   gh issue view <n> --json body -q .body > body.txt
   gh pr view <n> --json body -q .body > body.txt
   # For comments:
   gh api repos/<owner>/<repo>/issues/<n>/comments | jq -r '.[].body' > body.txt
   ```
3. **Replace** Markdown image syntax with HTML:
   ```bash
   # ![alt text](https://user-images.githubusercontent.com/...)
   # becomes:
   # <img src="https://user-images.githubusercontent.com/..." width="600" alt="alt text">
   ```
4. **Update** the content:
   ```bash
   gh issue edit <n> --body-file body.txt
   gh pr edit <n> --body-file body.txt
   # For the latest comment:
   gh issue comment <n> --edit-last --body-file body.txt
   gh pr comment <n> --edit-last --body-file body.txt
   ```

**Important**: Do not convert videos. Only convert images.

Always verify rendering afterwards by viewing the issue or PR in a browser.

## Important Guidelines

1. **Creating/editing issues, PRs, and comments is an external write.** Only do it when the user explicitly asks.
2. **Max 50 files** per command.
3. **Image and video only.** Other file types are not supported.
4. **Same file cannot be attached twice** in one command.
5. **Push access required.** The command will fail without proper permissions.
6. **GitHub.com and GitHub Enterprise Cloud only.** Does not work with GitHub Enterprise Server.

## Examples

### Post a Reproduction Screenshot

```bash
gh issue comment 789 --attach './repro.png#Application crash on startup'
```

### Create PR with Before/After Comparison

```bash
# Create body.md with references
cat > body.md <<EOF
## Changes
Updated the button styling.

Before:
![Before](./before.png)

After:
![After](./after.png)
EOF

# Create PR with attachments
gh pr create \
  --title "feat(ui): update button styling" \
  --body-file body.md \
  --attach ./before.png \
  --attach ./after.png
```

### Add Video Demo to PR Comment

```bash
gh pr comment 123 --attach './demo.mp4'
```

### Japanese Alt Text

```bash
gh issue comment 456 --attach './error-state.png#エラー状態のスクリーンショット'
```

### Complete Workflow with HTML Conversion

```bash
# 1. Create issue with image
gh issue create \
  --title "Layout bug in mobile view" \
  --body "Screenshot attached" \
  --attach './mobile-bug.png#Mobile layout issue'

# 2. Get the issue number (e.g., 101)
ISSUE=101

# 3. Fetch the body
gh issue view $ISSUE --json body -q .body > body.txt

# 4. Edit body.txt to convert Markdown image to HTML
# Replace: ![Mobile layout issue](https://...)
# With: <img src="https://..." width="400" alt="Mobile layout issue">

# 5. Update the issue
gh issue edit $ISSUE --body-file body.txt

# 6. Verify in browser
gh issue view $ISSUE --web
```

## Troubleshooting

**"This command requires push access"**: Ensure you have write permissions to the repository.

**"File type not supported"**: Only images and videos can be attached. Use `gh release upload` for other file types.

**"Maximum attachment limit exceeded"**: You can attach up to 50 files per command. Split into multiple commands if needed.

**Reference not rewritten**: Ensure the path in the body Markdown exactly matches the file path passed to `--attach`.

## Related Commands

- `gh release upload` - Upload any file type to a release
- `gh issue view` - View issue details
- `gh pr view` - View pull request details
- `gh api` - Make raw API calls for advanced operations
