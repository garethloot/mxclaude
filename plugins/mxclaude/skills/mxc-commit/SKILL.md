---
name: mxc-commit
description: Commit the uncommitted changes in a Mendix project with a clear, human-readable message, written from the actual model and file changes. Use when the user asks to commit (or commit and push) their Mendix work.
---

# Commit Mendix changes with a good message

## 1. Write the message

Follow steps 1 to 3 of the `mxc-commit-message` skill
(`../mxc-commit-message/SKILL.md` in this plugin): collect the changes, work out
what changed for the app, and write the message. Skip its clipboard step.

## 2. Check what would be committed

Both ways of committing below take **every** change in the working copy, so
check the list first.

* Stop if it contains files that must never be committed: `.mxcli/`
  (mxcli's catalog cache), `.claude/`, `.mendix-cache/`, `deployment/`,
  `theme-cache/`, `*.mpr.bak`, `project-settings.user.json`. Tell the user
  which ones, and suggest adding them to the project's `.gitignore` (shared
  with the team) or `.git/info/exclude` (this machine only). Change those
  files only when the user agrees.
* Stop if there are conflicts.
* If the changes mix unrelated work, say so: the user may want to commit part
  of it in Studio Pro instead.

## 3. Confirm

Show the user the message and a one-line summary of what goes in. Ask, in the
same question, whether to commit locally only or commit and push, unless
they already said "commit and push" or "push". Commit only after the user
approves the message. If they reject it, ask what they want instead; never
reuse a rejected message.

## 4. Commit

**Studio Pro open** (`<App>.mpr.lock` exists): commit through Studio Pro, so
its version control stays in step.

1. Re-read `/version-control/changes.json` (the `mendix-studio-pro` MCP
   server's `read_file`) right before committing. If it is empty, tell the
   user there is nothing to commit and stop.
2. Find the handler once with `query_handlers` (keyword `commit`), get its
   details, then run it: `execute_handler` with name `vc_commit` and
   `{"message": "<message>"}`.
3. Report the result state: `Success` (with the revision if given),
   `NothingToCommit`, `Conflicted` (resolve conflicts first),
   `UpdateNecessary` (pull first) or `Failure`.
4. Push only when asked: read `/version-control/commits.json`, and only if a
   commit has `syncStatus: "Local"`, run `execute_handler` with `vc_push`.
   Repeat its result to the user word for word.

**Studio Pro closed:** commit with mxcli, which stages the way Studio Pro
does and adds the metadata note Studio Pro needs (plain `git commit` and
`git push` lose that note).

1. `mxcli git commit -m "<message>" -p <App>.mpr --dry-run`, and check the
   file list against step 2.
2. `mxcli git commit -m "<message>" -p <App>.mpr`, with `--push` only when
   the user asked to push.
3. Report the commit hash (`git log -1 --oneline`), and whether the push
   happened.

Never amend, rebase, reset or force-push.
