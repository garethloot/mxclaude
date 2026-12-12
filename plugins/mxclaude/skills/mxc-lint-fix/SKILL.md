---
name: mxc-lint-fix
description: Run mxcli lint on a Mendix project, triage the findings and fix them. Use when the user asks to lint, clean up, or fix lint warnings in a Mendix app.
---

# Lint and fix a Mendix app

1. Run `mxcli lint -p <App>.mpr --format json` and group the findings by rule
   and module.
2. Show the user a short summary: counts per severity, the top rules, and
   which findings are from the central `GBS###` rules.
3. Fix errors first, then warnings, one rule at a time. Make each fix the
   way the mendix-workflow rule says for the current route
   (`mxc-change-mxcli` with Studio Pro closed, `mxc-change-studio` with it
   open). For a GBS finding, the matching snippet shows the expected result.
   Re-run lint after each rule to confirm the count drops.
4. If a finding is intentional, ask the user before turning the rule off or
   changing its severity in `.claude/lint-config.yaml`. For a large backlog,
   suggest `mxcli lint --update-baseline` so only new findings are reported.
5. If a central `GBS###` rule looks wrong, say so: it is fixed in the central
   mxclaude repo (`plugins/mxclaude/lint-rules/`), not in the project:
   the plugin overwrites the copies in `.claude/lint-rules/` at session start.
