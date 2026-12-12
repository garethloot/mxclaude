---
name: mxc-change-studio
description: Change a Mendix app that IS open in Studio Pro (entities, microflows, pages, security) over MCP, through mxcli --mcp or Studio Pro's own lisp_run_script and pg_* tools, then lint. Use for any add or change request while the app is open in Studio Pro. When it is closed, use mxc-change-mxcli instead.
---

# Change an open Mendix app over MCP

Every model change goes to the running Studio Pro, so it shows up in the
open model at once and Studio Pro never holds a stale copy of the `.mpr`.
Never run mxcli without `--mcp` for a write while the app is open.

## 1. Connect and see what each way can write

At the start of a session, and again after a timeout or connection error:

```
mxcli mcp capabilities -p <App>.mpr --mcp http://localhost:7782/mcp
```

* `-p` must be the `.mpr` Studio Pro has open. Keep the host as `localhost`:
  Studio Pro rejects any other Host header.
* Inside a devcontainer, add `--mcp-dial host.docker.internal:<port>` and
  follow the bridge steps on https://www.mxcli.org/tools/mcp-connect.html.
* Before the first write with Studio Pro's own tools, read the
  `mendix://studio-pro/system-prompt` resource of the `mendix-studio-pro`
  server. It has the Lisp syntax and the rules for `lisp_run_script` and
  `pg_*`, and lists the document types they support.

There are two ways to write. Between them, nearly every change can be made:

| Way | Use it for |
| --- | --- |
| mxcli with `--mcp` | Every document type `capabilities` lists as authorable (with Studio Pro 11.17: pages only). Prefer it when both ways work: one script replaces many tool calls. |
| `lisp_run_script` and `pg_*` | Everything else: entities, microflows, enumerations, constants, Java actions, security, navigation. |

"mxcli can't do this over MCP" is never a reason to stop: switch to Studio
Pro's tools. Ask the user only when neither way can make the change.

## 2. Look before you change

Reads (`DESCRIBE`, `SHOW`, `mxcli lint`) come from the local `.mpr` and need
no `--mcp`. A document changed over MCP may read stale until Studio Pro has
saved it.

## 3. Build from a snippet

Pick the snippet for each part of the change from the table in the
mendix-workflow rule (the files are in `../../snippets/` next to this
skill). Read it before you write anything.

* **Through mxcli** (pages): copy the snippet into `mdlsource/<change>.mdl`,
  rename, and change what the task needs.

  ```
  mxcli check mdlsource/<change>.mdl -p <App>.mpr --references
  mxcli exec mdlsource/<change>.mdl -p <App>.mpr --mcp http://localhost:7782/mcp
  ```
* **Through Studio Pro's tools** (most other things): the snippet is the
  specification. Build the same thing in Lisp: the same name and prefix,
  folder (pass it to `create`), parameters, return type and variable name
  (`$IsValid` for `VAL_`), activities in the same order, event registration
  and grants. Where Studio Pro's own skills (such as `folder-structure`)
  disagree with our conventions, ours win.

Build in dependency order: entity, then `VAL_`, `BCO_`, data sources and
actions, then edit pages, then overview pages.

## 4. Known limits

* Pages: neither `pg_*` nor mxcli can put a page in a folder over MCP. A new
  page lands in the module root. Tell the user which folder it belongs in
  (`<Entity>/Pages`) so they can move it in Studio Pro.
* A write that timed out may still have been applied. Check with `DESCRIBE`
  before you run it again, and write MDL so it is safe to run twice.

## 5. Check, lint and report

* After changes made with Studio Pro's tools, run its `check-errors` command
  through `lisp_run_script`. When `capabilities` lists `--mcp-check`, add it
  to mxcli writes so Studio Pro reports model errors.
* Run `mxcli lint -p <App>.mpr -m <Module>` once Studio Pro has saved. Fix
  findings your change introduced. Report pre-existing ones to the user
  instead of fixing them unasked.
* Report what changed, which way made each change, and the lint result.
