# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS011"
RULE_NAME = "PageName"
DESCRIPTION = "A page in an entity folder starts with <Entity>_ (a known suffix such as _Overview, _NewEdit or _View is suggested as a hint only); a home page is Home_<Desktop|Tablet|Phone>_<Default|UserRole>"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

# Override in .claude/lint-config.yaml under GBS011 -> options -> suffixes.
SUFFIXES = ["_Overview", "_New", "_Edit", "_NewEdit", "_View", "_Select",
            "_MultiSelect", "_Tooltip", "_Workflow"]
HOME = "^Home_(Desktop|Tablet|Phone)_([A-Za-z0-9]+)$"
UNIT_TESTS = "Unit Tests"

def report(p, message, suggestion, severity = None):
    loc = location(module = p.module_name, document_type = "Page", document_name = p.name)
    if severity:
        return violation(message = message, location = loc, suggestion = suggestion, severity = severity)
    return violation(message = message, location = loc, suggestion = suggestion)

def check():
    suffixes = get_list_option("suffixes", SUFFIXES)

    entity_names = {}           # module name -> {entity name: True}
    for e in entities():
        entity_names.setdefault(e.module_name, {})[e.name] = True
    roles = {}
    for r in user_roles():
        roles[r.name] = True

    violations = []
    for p in pages():
        # Home pages, wherever they are.
        if p.name.startswith("Home_"):
            found = find_all(p.name, HOME)
            if not found:
                violations.append(report(p,
                    "Home page '%s' should be named Home_<Desktop|Tablet|Phone>_<Default|UserRole>" % p.name,
                    "Rename to e.g. Home_Desktop_Default"))
            else:
                target = found[0][1]
                if target != "Default" and target not in roles:
                    violations.append(report(p,
                        "Home page '%s' names user role '%s', which does not exist" % (p.name, target),
                        "Use Default, or the name of an existing user role"))
            continue

        # Pages in an entity folder: <Entity>_..., preferably ending in a known suffix.
        segments = p.folder.split("/") if p.folder else []
        known = entity_names.get(p.module_name, {})
        entity = None
        if len(segments) >= 1 and segments[0] in known:
            entity = segments[0]
        elif len(segments) >= 1 and segments[0].startswith("_") and " " in segments[0]:
            entity = segments[0].split(" ", 1)[1]      # '_<OtherModule> <Entity>'
        if entity == None:
            continue

        if not p.name.startswith(entity + "_"):
            violations.append(report(p,
                "Page '%s' is in the %s folder, so its name should start with %s_" % (p.name, entity, entity),
                "Rename to %s_<Purpose>, e.g. %s_Overview or %s_NewEdit" % (entity, entity, entity)))
            continue

        # The suffix is a recommendation, reported as a hint only.
        has_suffix = False
        for s in suffixes:
            if p.name.endswith(s):
                has_suffix = True
                break
        if not has_suffix:
            violations.append(report(p,
                "Page '%s' does not end with a known suffix (%s)" % (p.name, ", ".join(suffixes)),
                "Use a known suffix if one fits; otherwise this hint can be ignored",
                severity = "hint"))
    return violations
