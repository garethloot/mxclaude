---
name: mxc-commit-message
description: Write a clear, human-readable git commit message for the uncommitted changes in a Mendix project and copy it to the clipboard. Never commits. Use when the user asks for a commit message, or what changed, without asking to commit.
---

# Write a commit message and copy it to the clipboard

This skill only writes the message. It never stages, commits or pushes. For
that, use the `mxc-commit` skill.

The model lives in binary files (`*.mpr`, `mprcontents/*.mxunit`), so
`git diff` shows nothing readable. Read model changes through Studio Pro or
mxcli instead.

## 1. Collect the changes

Work from the folder that holds `<App>.mpr`.

**Which documents changed:**

* **Studio Pro open** (`<App>.mpr.lock` exists): read
  `/version-control/changes.json` with the `mendix-studio-pro` MCP server's
  `read_file`. It lists every added, modified and deleted document
  (`changedDocuments`, with type and module) and every changed file
  (`changedFiles`), including work not saved to disk yet.
* **Studio Pro closed:** run `git status --porcelain`.

**What changed inside them:**

* **Model:** run `mxcli diff-local -p <App>.mpr -q`. It prints each added,
  changed or removed document as MDL against `HEAD`. Units that changed only
  in properties MDL doesn't show (navigation, security, indexes) appear as
  one line naming those properties. With Studio Pro open this reads the disk,
  so unsaved changes are missing: use the document list from
  `changes.json` for those, or ask the user to save.
* **Other files** (`javasource/`, `javascriptsource/`, `themesource/`,
  `widgets/`, `userlib/`, `.gitignore`, ...): `git diff` and, for new files,
  read the file.

**Leave out** what doesn't belong in a commit: `.mxcli/`, `.mendix-cache/`,
`deployment/`, `theme-cache/`, `*.mpr.lock`, `*.mpr.bak`,
`project-settings.user.json`, `.claude/`, and the `.mpr` /
`mprcontents/<id>.mxunit` files themselves (describe the documents, not the
files that store them).

**Style:** run `git log --oneline -10` and match the language and style of
earlier messages. Default to English.

If there is nothing to commit, say so and stop.

## 2. Work out what changed for the app

Describe what the app now does, not which files moved.

* Group related changes into one item: a new entity with its overview page,
  NewEdit page and ACT_ / DSL_ / DSS_ flows is one feature ("Exercises can be
  created, edited and listed"), not seven additions.
* Leave out noise: `@position` / `@start` coordinate changes, domain model
  layout moves, theme files Studio Pro regenerates for a new or renamed
  module (`themesource/<module>/...` with default content).
* Mention removals and renames explicitly; reviewers need those most.
* Call out risky changes: security (roles, access rules), changed entity
  attributes or associations (data migration), published APIs, scheduled
  events, constants, navigation.
* Don't guess intent. If you can't tell why something changed, describe what
  changed, and ask the user for the reason when it matters.

## 3. Write the message

```
<Subject: what the change does for the app, imperative, max 72 characters>

<One or two sentences: why, or what the user can now do.>

<Module>:
- <plain-language change>
- <plain-language change>

<Module>:
- ...

<Only when relevant> Watch out: <security, data, API or migration impact>
```

* Subject in the imperative ("Add exercise overview", not "Added" or
  "Changes"), no full stop, no `feat:`-style prefix unless earlier commits
  use one.
* Name documents only where it helps a reviewer find them
  (`Exercises.ACT_Exercise_Save`); otherwise use plain words.
* Keep it short enough to read in 20 seconds. Several unrelated changes: say
  so, and suggest splitting them over separate commits.

## 4. Copy it to the clipboard

Write the message to a temporary file, then copy that file, so line breaks
survive:

* Windows (PowerShell): `Get-Content -Raw <file> | Set-Clipboard`
* macOS: `pbcopy < <file>`
* Linux: `wl-copy < <file>`, or `xclip -selection clipboard < <file>`

Then show the message in your reply as well, and say it is on the clipboard,
ready to paste into Studio Pro's Commit dialog. If copying fails, say so; the
message in the reply is the fallback.
