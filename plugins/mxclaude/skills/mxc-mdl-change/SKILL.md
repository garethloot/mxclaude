---
name: mxc-mdl-change
description: Make a change to a Mendix app (entities, microflows, pages, security) with mxcli and MDL, then verify it with lint. Use for any request to add or change something in a Mendix project.
---

# Change a Mendix app with mxcli

1. **Look before you change.** Use mxcli to read the current state of the
   module, entity, microflow or page you are about to change, so the MDL
   matches what exists.
2. **Write the MDL** in a file under `mdlsource/`, following the mxcli skill
   for the kind of change (for example `write-microflows`, `create-page`,
   `generate-domain-model`) and the mxclaude rules loaded at session start.
3. **Check syntax** of the MDL before applying it (mxcli `check-syntax`
   skill). Fix errors and check again.
4. **Apply** the MDL with mxcli.
5. **Lint**: run `mxcli lint -p <App>.mpr`. Fix findings your change
   introduced. Report pre-existing findings to the user instead of fixing
   them unasked.
6. **Report** what changed, which MDL file did it, and the lint result.
