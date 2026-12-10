# Working on Mendix projects with mxcli

These rules come from the central mxclaude repo. Edit them there, not in the
project.

## Core rule

* **App open in Studio Pro:** never let mxcli write the app directly. Every
  change goes to the running Studio Pro over MCP.
* **App not open:** mxcli may write the app directly, but only from a clean
  git state, so there is a commit to return to if something breaks.

Never edit the `.mpr` file or `mprcontents/` by hand in either case.

Before the first change of a session, find out which case applies. The app
is open when a `<App>.mpr.lock` file sits next to the `.mpr` or
`mxcli mcp capabilities` (below) connects. If the lock file is there but the
connection fails, ask the user: the port may have changed, or the lock may be
left over from a crash. Check again when the user says they opened or closed
Studio Pro.

## When the app is open: change it over MCP

Every model change goes to the running Studio Pro over MCP, so it shows up in
the open model at once and Studio Pro never ends up with a stale copy of the
`.mpr`. There are two ways in, and between them nearly every change can be
made:

1. **mxcli with `--mcp`** (https://www.mxcli.org/tools/mcp-connect.html):
   MDL that mxcli forwards to Studio Pro. Use it for every document type
   `mxcli mcp capabilities` lists as authorable.
2. **Studio Pro's own MCP tools** (the `mendix-studio-pro` server):
   `lisp_run_script` creates and updates entities, microflows,
   enumerations, constants, Java actions, security, navigation and more, and
   `pg_*` handles pages. Use these for everything mxcli cannot write over MCP.
   Before the first change of a session, read the resource
   `mendix://studio-pro/system-prompt`: it holds the Lisp syntax and the
   rules for these tools, and lists the document types it supports. Pass the
   target folder to `create`, following our folder conventions. Where Studio
   Pro's own skills (such as `folder-structure`) disagree with our
   conventions, ours win.

So "mxcli can't do this over MCP" is never a reason to stop: switch to
Studio Pro's tools. Stop and ask the user only when neither way can make the
change.

* Every mxcli command that changes the model carries `--mcp`:

  ```
  mxcli exec changes.mdl -p <App>.mpr --mcp http://localhost:7782/mcp
  mxcli -p <App>.mpr --mcp http://localhost:7782/mcp -c "<one statement>"
  ```

  `-p` must be the same `.mpr` Studio Pro has open. Keep the host in the URL
  as `localhost`: Studio Pro rejects any other Host header.
* At the start of a session, and again after a timeout or connection error,
  run:

  ```
  mxcli mcp capabilities -p <App>.mpr --mcp http://localhost:7782/mcp
  ```

  It shows which document types mxcli can write in this Studio Pro session.
  Send MDL only for those; make every other change with Studio Pro's own
  tools. With Studio Pro 11.17, mxcli can write only pages over MCP, so most
  changes go through `lisp_run_script`.
* Inside a devcontainer, add `--mcp-dial host.docker.internal:<port>` and
  follow the bridge steps on the page above.
* Pages: neither `pg_*` nor mxcli can put a page in a folder. A new page
  lands in the module root; tell the user which folder it belongs in so they
  can move it in Studio Pro.
* Reads (`SHOW`, `DESCRIBE`, `mxcli lint`) come from the local `.mpr` and need
  no `--mcp`. A document changed over MCP may read stale until Studio Pro has
  saved it.
* A write that timed out may still have been applied. Re-check with
  `DESCRIBE` before re-running, and write MDL so it is safe to run twice.
* When both ways can make a change, prefer mxcli: it turns a script into far
  fewer tool calls.
* After changes made with Studio Pro's tools, run its `check-errors` command
  through `lisp_run_script`.

## When the app is not open: mxcli directly, from a clean git state

* Before the first write, run `git status --porcelain` in the project folder.
  It must print nothing. If it lists changes, stop: show the user what is
  uncommitted and ask them to commit or stash it. Don't commit, stash or
  discard anything yourself unless the user asks.
* Note the commit you start from (`git rev-parse --short HEAD`) and tell the
  user, so they know what to return to.
* Then write with mxcli without `--mcp`: `mxcli exec changes.mdl -p <App>.mpr`.
* If something breaks, tell the user and offer to go back to that commit.
  Restore files (`git restore`, `git clean`) only after the user agrees.
* Leave committing the result to the user, unless they ask you to.
* If Studio Pro gets opened while you work, stop writing directly and switch
  to MCP.

## Check, lint, and keep mxcli's files alone

* Before running MDL that changes the model, check its syntax first with
  `mxcli check <file>.mdl -p <App>.mpr`, then apply it.
* After a change, run `mxcli lint -p <App>.mpr` and fix new findings before
  calling the work done. When `capabilities` shows `--mcp-check` as available,
  also pass `--mcp-check` so Studio Pro reports model errors. Don't silence a
  rule to make lint pass; change `.claude/lint-config.yaml` only when the user
  agrees.
* Keep project notes in `CLAUDE.md` / `AGENTS.md` outside the
  `<!-- mxcli:begin -->` / `<!-- mxcli:end -->` markers. `mxcli init
  --sync-skills` rewrites everything between them.
* Don't edit the skills mxcli ships in `.claude/skills/` or
  `.ai-context/skills/`: the next sync overwrites them. Put changes in the
  central mxclaude repo instead.
