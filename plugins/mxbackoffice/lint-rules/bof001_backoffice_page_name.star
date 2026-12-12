# Central rule from mxbackoffice. Copied into .claude/lint-rules/ by the mxbackoffice plugin.
# Edit it in the mxclaude repo (plugins/mxbackoffice/), not in a project.

RULE_ID = "BOF001"
RULE_NAME = "BackofficePageName"
DESCRIPTION = "A page that uses a back-office layout (Responsive_Backoffice_DataView or Responsive_Backoffice_DetailView) is named <Entity>_BOF_<Rest>, e.g. Customer_BOF_Overview"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

# Override in .claude/lint-config.yaml under BOF001 -> options -> layouts / marker.
# Layout names without module, so renaming the module does not switch the rule off.
LAYOUTS = [
    "Responsive_Backoffice_DataView",
    "Responsive_Backoffice_DetailView",
]
MARKER = "BOF"

def check():
    names = get_list_option("layouts", LAYOUTS)
    marker = get_option("marker", MARKER)

    # Page qualified name -> layout it uses, from the catalog's layout references.
    layout_of = {}
    for l in layouts():
        if l.name not in names:
            continue
        for r in refs_to(l.qualified_name):
            if r.source_type == "PAGE":
                layout_of[r.source_name] = l.qualified_name

    entity_names = {}           # module name -> {entity name: True}
    for e in entities():
        entity_names.setdefault(e.module_name, {})[e.name] = True

    violations = []
    for p in pages():
        layout = layout_of.get(p.qualified_name)
        if layout == None:
            continue

        # The entity is the page's entity folder (Customer/Pages -> Customer).
        segments = p.folder.split("/") if p.folder else []
        entity = None
        if len(segments) >= 1 and segments[0] in entity_names.get(p.module_name, {}):
            entity = segments[0]

        if entity != None:
            wanted = entity + "_" + marker + "_"
            if p.name.startswith(wanted) and len(p.name) > len(wanted):
                continue
            rest = p.name
            for start in [wanted, entity + "_", marker + "_"]:
                if rest.startswith(start):
                    rest = rest[len(start):]
                    break
            shape = "%s<Rest>" % wanted
            suggestion = "Rename to %s%s" % (wanted, rest)
        else:
            if matches(p.name, "^[A-Z][A-Za-z0-9]*_" + marker + "_.+"):
                continue
            shape = "<Entity>_%s_<Rest>" % marker
            suggestion = "Rename to <Entity>_%s_%s" % (marker, p.name)

        violations.append(violation(
            message = "Page '%s' uses layout %s, so its name should be %s" % (p.name, layout, shape),
            location = location(module = p.module_name, document_type = "Page", document_name = p.name),
            suggestion = suggestion,
        ))
    return violations
