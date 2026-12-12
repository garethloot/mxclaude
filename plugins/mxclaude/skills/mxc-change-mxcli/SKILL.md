---
name: mxc-change-mxcli
description: Change a Mendix app that is NOT open in Studio Pro (entities, microflows, pages, security) by writing MDL and applying it with mxcli, then lint. Use for any add or change request in a Mendix project while Studio Pro is closed. When the app is open, use mxc-change-studio instead.
---

# Change a closed Mendix app with mxcli

## 1. Start from a clean git state

* Run `git status --porcelain` in the project folder. It must print nothing.
  If it lists changes, stop: show the user what is uncommitted and ask them
  to commit or stash it. Don't commit, stash or discard anything yourself
  unless the user asks.
* Note the starting commit (`git rev-parse --short HEAD`) and tell the user,
  so they know what to return to.
* If Studio Pro gets opened while you work, stop and switch to
  `mxc-change-studio`.

## 2. Look before you change

Read the current state of what you are about to change (`DESCRIBE`, `SHOW`),
so the MDL matches what exists. If a similar document is already in the
project, read it too: it shows the project's own patterns.

## 3. Write the MDL from a snippet

* Pick the snippet for each part of the change from the table in the
  mendix-workflow rule (the files are in `../../snippets/` next to this
  skill). Copy it, then rename and change only what the task needs. Keep the
  prefix, folder, return type, event and grant pattern.
* For anything no snippet covers, follow mxcli's own skills
  (`write-microflows`, `create-page`, `generate-domain-model`, ...) and
  `mxcli syntax <topic>`. Our naming and folders from
  `mendix-conventions` win over theirs.
* Put the script in `mdlsource/<change>.mdl`, starting with `mdl 1;`. Order
  the statements so each one only uses what already exists: entity, then
  `VAL_`, `BCO_`, data sources and actions, then edit pages, then overview
  pages.
* Write `create or modify` so the script is safe to run twice.

## 4. Check, then apply

```
mxcli check mdlsource/<change>.mdl -p <App>.mpr --references
mxcli diff -p <App>.mpr mdlsource/<change>.mdl      # optional: what it will change
mxcli exec mdlsource/<change>.mdl -p <App>.mpr
```

Fix every error and warning from `check` before you run `exec`. Treat info
notes as hints.

## 5. Lint and report

* Run `mxcli lint -p <App>.mpr -m <Module>`. Fix findings your change
  introduced, and re-run until they are gone. Report pre-existing findings to
  the user instead of fixing them unasked.
* If something broke, tell the user and offer to go back to the starting
  commit. Run `git restore` / `git clean` only after they agree.
* Report what changed, which MDL file did it, and the lint result. Leave
  committing to the user unless they ask (`mxc-commit`).
