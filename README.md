# mxclaude

Central Claude Code skills, rules and Starlark lint rules for Mendix projects
built with [mxcli](https://www.mxcli.org/). Edit them here once; every linked
project picks up the change.

## Layout

```
mxclaude/
├── rules/          # always-on guidance, linked as .claude/rules/mxclaude/
├── skills/         # one folder per skill, each linked as .claude/skills/<name>/
│   └── mxc-*/SKILL.md
├── lint-rules/     # Starlark rules, each linked into .claude/lint-rules/
│   └── gbs###_*.star
├── templates/      # copied (not linked) starting points, e.g. lint-config.yaml
└── scripts/
    ├── link.ps1    # Windows
    └── link.sh     # macOS / Linux / devcontainer
```

## Why it links pieces, not whole folders

`mxcli init --sync-skills` runs at every Claude session start and rewrites the
files mxcli ships: its skills in `.claude/skills/` and `.ai-context/skills/`,
its bundled rules in `.claude/lint-rules/`, and the part of `CLAUDE.md` /
`AGENTS.md` between the `<!-- mxcli:begin -->` and `<!-- mxcli:end -->`
markers. If you linked a whole `.claude/skills` or `.claude/lint-rules` folder
here, those writes would land in this repo.

So the scripts link:

| From here | Into each project | Link type |
| --- | --- | --- |
| `rules/` | `.claude/rules/mxclaude/` | one folder link |
| `skills/<name>/` | `.claude/skills/<name>/` | one folder link per skill |
| `lint-rules/*.star` | `.claude/lint-rules/*.star` | one file link per rule |

`CLAUDE.md` is left alone. Claude Code loads every `.md` in `.claude/rules/`
on its own, so nothing needs to go into `CLAUDE.md`, and mxcli's markers stay
untouched.

## Naming, so nothing collides with mxcli

* Skills: `mxc-<name>` folders.
* Lint rules: file `gbs###_<name>.star` with `RULE_ID = "GBS###"`. mxcli
  treats any file name it does not ship as your own rule and never overwrites
  it.
* Start every central lint rule with a comment line that contains the word
  `mxclaude` (see `lint-rules/gbs002_entity_folder_name.star`). On Windows the
  script uses it to recognise its own hard-linked copies.

## Usage

Windows (PowerShell):

```powershell
# link into one project
C:\Users\gareth\mxclaude\scripts\link.ps1 -Project C:\path\to\mendix-app

# remove the links again (only links that point here are removed)
C:\Users\gareth\mxclaude\scripts\link.ps1 -Project C:\path\to\mendix-app -Remove

# link skills and rules into your user profile (~\.claude) for every project
C:\Users\gareth\mxclaude\scripts\link.ps1 -Global
```

macOS / Linux / inside a devcontainer:

```bash
~/mxclaude/scripts/link.sh /path/to/mendix-app
~/mxclaude/scripts/link.sh /path/to/mendix-app --remove
~/mxclaude/scripts/link.sh --global
```

Re-run the script after adding a new skill or lint rule here, so the new
item gets its own link. Existing links pick up edits immediately.

### Windows notes

* If PowerShell refuses to run the script, start it with
  `powershell -ExecutionPolicy Bypass -File C:\Users\gareth\mxclaude\scripts\link.ps1 -Project ...`

* Folder links are junctions, which need no special rights.
* File links (lint rules) are symbolic links, which need **Developer Mode**
  (Settings → System → For developers) or an admin shell. Without it the
  script falls back to hard links and warns you: hard links break when git
  replaces the file here (e.g. after `git pull`), so re-run the script then.
* The script adds the links to the project's `.git/info/exclude` (local only,
  never committed) so they don't show up in the project's git status. Pass
  `-NoExclude` to skip that.

### Devcontainers

`mxcli init` sets up a devcontainer. A link to `C:\Users\gareth\mxclaude`
does not resolve inside the container. Either mount this folder into the
container (add a `mounts` entry in `.devcontainer/devcontainer.json`) and run
`link.sh` inside it, or work on the host.

## Checking it works

```bash
mxcli lint -p App.mpr --list-rules   # GBS### rules should show up as Starlark rules
```

In Claude Code, `/skills` should list the `mxc-*` skills, and `/memory`
should show the files under `.claude/rules/mxclaude/`.
