# Working on Mendix projects

These rules come from the central mxclaude repo. Edit them there, not in the
project.

## Pick the route before the first change

* **App open in Studio Pro:** every change goes to the running Studio Pro
  over MCP. Never let mxcli write the app directly. Use the
  `mxc-change-studio` skill.
* **App not open:** mxcli writes the app directly, but only from a clean git
  state, so there is a commit to go back to. Use the `mxc-change-mxcli` skill.

Never edit the `.mpr` file or `mprcontents/` by hand in either case.

The app is open when a `<App>.mpr.lock` file sits next to the `.mpr`, or when
`mxcli mcp capabilities -p <App>.mpr --mcp http://localhost:7782/mcp`
connects. If the lock file is there but the connection fails, ask the user:
the port may have changed, or the lock may be left over from a crash. Check
again when the user says they opened or closed Studio Pro, and switch routes.

## Start from a snippet

The snippets below are checked MDL that already follows our conventions:
names, folders, return types, events and grants. Copy the one that fits,
then rename (`Sales` → module, `Customer` → entity) and change only the
parts the task asks for. Keep the folder, prefix, return and grant pattern.
On the Studio Pro route, a snippet is the specification of what to build,
even when you write it with Studio Pro's own tools. Each file's header lists
the conventions it follows.

| Building | Snippet |
| --- | --- |
| Entity with access rules | `{{PLUGIN_ROOT}}/snippets/entity.mdl` |
| `VAL_` validation flow | `{{PLUGIN_ROOT}}/snippets/val.mdl` |
| `BCO_` before-commit event that calls `VAL_` | `{{PLUGIN_ROOT}}/snippets/bco.mdl` |
| `DSL_` list data source | `{{PLUGIN_ROOT}}/snippets/dsl.mdl` |
| `DSS_` single-object data source | `{{PLUGIN_ROOT}}/snippets/dss.mdl` |
| `ACT_` action flow | `{{PLUGIN_ROOT}}/snippets/act.mdl` |
| `<Entity>_NewEdit` page | `{{PLUGIN_ROOT}}/snippets/page-newedit.mdl` |
| `<Entity>_Overview` page | `{{PLUGIN_ROOT}}/snippets/page-overview.mdl` |

When the project has its own rules for the same thing (in its
`.claude/rules/`), the project's rules win.

## Lint, and leave mxcli's files alone

* After a change, run `mxcli lint -p <App>.mpr` and fix new findings before
  calling the work done. Don't silence a rule to make lint pass; change
  `.claude/lint-config.yaml` only when the user agrees.
* Keep project notes in `CLAUDE.md` / `AGENTS.md` outside the
  `<!-- mxcli:begin -->` / `<!-- mxcli:end -->` markers. `mxcli init
  --sync-skills` rewrites everything between them.
* Don't edit the skills mxcli ships in `.claude/skills/` or
  `.ai-context/skills/`: the next sync overwrites them. Put changes in the
  central mxclaude repo instead.
