# mxclaude

A Claude Code plugin marketplace with skills, rules and Starlark lint rules
for Mendix projects built with [mxcli](https://www.mxcli.org/). Edit them here
once; every project that has the plugin installed picks up the change.

## Layout

```
mxclaude/
├── .claude-plugin/marketplace.json   # the marketplace (plugins: mxclaude, mxbackoffice)
└── plugins/
    ├── mxclaude/       # general Mendix conventions, for every Mendix project
    │   ├── .claude-plugin/plugin.json
    │   ├── skills/         # mxc-* skills, loaded by Claude Code as plugin skills
    │   ├── rules/          # always-on guidance, injected at session start
    │   ├── lint-rules/     # gbs###_*.star, copied into .claude/lint-rules/
    │   ├── snippets/       # MDL starting points the change skills copy from
    │   ├── templates/      # starting points to copy by hand, e.g. lint-config.yaml
    │   └── hooks/
    │       ├── hooks.json
    │       └── session-start.sh
    └── mxbackoffice/   # back office, for apps with a Backoffice module
        ├── .claude-plugin/plugin.json
        ├── skills/mxc-backoffice/   # SKILL.md plus references/*.md
        ├── lint-rules/     # bof###_*.star, copied into .claude/lint-rules/
        └── hooks/          # session-start.sh: lint rule sync only
```

## Install

In Claude Code:

```
/plugin marketplace add garethloot/mxclaude
/plugin install mxclaude@mxclaude
/plugin install mxbackoffice@mxclaude     # only for apps with a Backoffice module
```

Or for the whole team, commit this to a Mendix project's
`.claude/settings.json`; Claude Code then offers to install it when someone
trusts the folder:

```json
{
  "extraKnownMarketplaces": {
    "mxclaude": {
      "source": { "source": "github", "repo": "garethloot/mxclaude" }
    }
  },
  "enabledPlugins": {
    "mxclaude@mxclaude": true,
    "mxbackoffice@mxclaude": true
  }
}
```

Get updates with `/plugin marketplace update mxclaude`, or turn on
auto-update for the marketplace in `/plugin`. Bump `version` in both the
plugin's `plugin.json` and its entry in `marketplace.json` when you release a
change. Each plugin has its own version.

To try local edits before pushing:
`/plugin marketplace add C:\Users\gareth\mxclaude` (or `claude --plugin-dir
plugins/mxclaude` for one session).

## What mxclaude does

* **Skills**: `mxc-commit`, `mxc-commit-message`, `mxc-lint-fix`, and one
  skill per way of changing an app: `mxc-change-mxcli` (Studio Pro closed:
  MDL straight into the app, from a clean git state) and
  `mxc-change-studio` (Studio Pro open: over MCP, through `mxcli --mcp` or
  Studio Pro's own tools). The always-on `mendix-workflow` rule says which
  one applies. As plugin skills they show up as `/mxclaude:mxc-commit` and
  so on, and never collide with the skills mxcli writes into
  `.claude/skills/`.
* **Rules** (`rules/*.md`, always loaded): `mendix-conventions` (naming,
  folders, security), `mendix-workflow` (which change route, snippets,
  lint) and `mendix-validation-flows` (the design of every `VAL_` flow,
  pointing to `snippets/val.mdl`).
* **Snippets** (`snippets/*.mdl`): checked MDL that already follows our
  conventions (entity, `VAL_`, `BCO_`, `DSL_`, `DSS_`, `ACT_`, `_NewEdit`
  and `_Overview` pages), built on an example `Sales.Customer`. Both change
  skills start from them; on the Studio Pro route they are the specification
  for what to build with Lisp. The rule lists them with absolute paths: the
  hook replaces `{{PLUGIN_ROOT}}` in rules with the plugin's folder.
* **SessionStart hook** (`hooks/session-start.sh`), which only acts when the
  project folder holds an `<App>.mpr`:
  * It adds `rules/*.md` to the session context. Plugins cannot ship
    `.claude/rules/` files, so this replaces the old linked rules folder.
    `CLAUDE.md` is left alone, so mxcli's `<!-- mxcli:begin -->` /
    `<!-- mxcli:end -->` section stays untouched.
  * It copies `lint-rules/*.star` into the project's `.claude/lint-rules/`,
    where `mxcli lint` finds them. It updates copies that changed, deletes
    central rules the plugin no longer ships, leaves files that are not
    mxclaude rules alone, and adds the copies to `.git/info/exclude`. It also
    replaces symlinks left by the old link scripts. Set
    `MXCLAUDE_NO_LINT_SYNC=1` to skip the copy.

The hook is a bash script. On Windows Claude Code runs hooks through Git
Bash, which it already needs.

## What mxbackoffice does

Install it next to mxclaude, in apps that have the `Backoffice` module. That
module provides the layouts `Responsive_Backoffice`,
`Responsive_Backoffice_DataView` and `Responsive_Backoffice_DetailView`, the
page templates `Responsive_Backoffice_Overview` and
`Popup_Backoffice_NewEdit`, the enumeration `ENU_DetailView_Mode`, and the
`backoffice-detailview` theme classes. A plugin can't ship a Mendix module,
so the app must have its own copy.

* **Skill** `mxc-backoffice`: builds the back office for one entity:
  overview and NewEdit pages, `VAL_` / `BCO_`, navigation and security. It
  first checks that the `Backoffice` module is complete and stops if
  anything is missing. Then it reads an existing back office in the project
  as the reference. Its `references/` hold the page specs, notes on the
  Studio Pro page tools (`pg_read_page`, `pg_patch_page`), and the
  checklist.
* **Lint rule** `BOF001` (`bof001_backoffice_page_name.star`): a page that
  uses a back-office layout is named `<Entity>_BOF_<Rest>`. It reports
  nothing in apps without those layouts. It has the options `layouts` and
  `marker`.
* **SessionStart hook**: copies `lint-rules/bof*.star` into
  `.claude/lint-rules/`, the same way mxclaude's hook does. A copy is "ours"
  when its first line contains `mxbackoffice`. The two hooks never touch
  each other's files (`gbs*` and `bof*`). `MXCLAUDE_NO_LINT_SYNC=1` skips
  this hook too.

## Naming, so nothing collides with mxcli

* Skills: `mxc-<name>` folders.
* Lint rules: file `gbs###_<name>.star` with `RULE_ID = "GBS###"` in
  mxclaude, and `bof###_<name>.star` with `RULE_ID = "BOF###"` in
  mxbackoffice. Each plugin's hook syncs and cleans up only its own prefix. mxcli
  treats any file name it does not ship as your own rule and never overwrites
  it.
* Start every central lint rule with a comment line that contains the word
  `mxclaude` (see `lint-rules/gbs002_entity_folder_name.star`), or
  `mxbackoffice` for that plugin's rules. The hook uses it to recognise its
  own copies.

## Moving from the link scripts

Projects linked with the old `scripts/link.*` keep working links until you
pull this version, which removes the source paths. After installing the
plugin, delete `.claude/rules/mxclaude` and the `.claude/skills/mxc-*` links
in each project, and `~/.claude/rules/mxclaude` and `~/.claude/skills/mxc-*`
if you used `--global`. The hook replaces the lint rule links by itself.

## Devcontainers

The plugin installs inside the container like anywhere else, so the old
mount of this folder is no longer needed.

## Checking it works

```bash
claude plugin validate .               # from this repo
mxcli lint -p App.mpr --list-rules     # GBS### rules show up as Starlark rules
```

### Snippets

Run this after changing a snippet, a convention or a GBS rule:

```bash
scripts/check-snippets.sh                 # syntax only, no app needed
scripts/check-snippets.sh path/to/App.mpr # also apply them to a copy of the app and lint
```

The second form copies the app to a temp folder, creates a `Sales` module,
applies every snippet in dependency order (`ORDER` in the script), and fails
on any error or warning that mxcli check or `mxcli lint -m Sales` reports,
with this repo's GBS rules. The app itself is never written. It needs an app
with Atlas_Core and without a `Sales` module. Add a new snippet to `ORDER`
too, or the script fails.

Change a convention and its snippet together: the snippet is what Claude
copies, and the lint rule catches what it gets wrong.

In Claude Code, `/plugin` lists `mxclaude` as installed and `/skills` lists
the `mxc-*` skills.
