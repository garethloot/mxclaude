# Working on Mendix projects with mxcli

These rules come from the central mxclaude repo. Edit them there, not in the
project.

* Change the Mendix model through `mxcli` and MDL, never by editing the
  `.mpr` file or `mprcontents/` directly.
* Before running MDL that changes the model, check its syntax first (see the
  mxcli `check-syntax` skill), then apply it.
* After a change, run `mxcli lint -p <App>.mpr` and fix new findings before
  calling the work done. Don't silence a rule to make lint pass; change
  `.claude/lint-config.yaml` only when the user agrees.
* Keep project notes in `CLAUDE.md` / `AGENTS.md` outside the
  `<!-- mxcli:begin -->` / `<!-- mxcli:end -->` markers. `mxcli init
  --sync-skills` rewrites everything between them.
* Don't edit the skills mxcli ships in `.claude/skills/` or
  `.ai-context/skills/`: the next sync overwrites them. Put changes in the
  central mxclaude repo instead.
