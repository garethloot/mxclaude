# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS011"
RULE_NAME = "PageName"
DESCRIPTION = "A page in an entity folder is named <Entity>_<Suffix> (_Overview, _New, _Edit, _NewEdit, _View, _Select, _MultiSelect, _Tooltip, _Workflow); a home page is Home_<Desktop|Tablet|Phone>_<Default|UserRole>"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

# Override in .claude/lint-config.yaml under GBS011 -> options -> suffixes.
SUFFIXES = ["_Overview", "_New", "_Edit", "_NewEdit", "_View", "_Select",
            "_MultiSelect", "_Tooltip", "_Workflow"]
HOME = "^Home_(Desktop|Tablet|Phone)_([A-Za-z0-9]+)$"
UNIT_TESTS = "Unit Tests"

def report(p, message, suggestion):
    return violation(
        message = message,
        location = location(module = p.module_name, document_type = "Page", document_name = p.name),
        suggestion = suggestion,
    )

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

        # Pages in an entity folder: <Entity>_..._<Suffix>.
        segments = p.folder.split("/") if p.folder else []
        known = entity_names.get(p.module_name, {})
        entity = None
        if len(segments) >= 1 and segments[0] in known:
            entity = segments[0]
        if entity == None:
            continue

        problems = []
        if not p.name.startswith(entity + "_"):
            problems.append("start with %s_" % entity)
        has_suffix = False
        for s in suffixes:
            if p.name.endswith(s):
                has_suffix = True
                break
        if not has_suffix:
            problems.append("end with one of %s" % ", ".join(suffixes))
        if problems:
            violations.append(report(p,
                "Page '%s' is in the %s folder, so its name should %s" % (p.name, entity, " and ".join(problems)),
                "Rename to %s_<Suffix>, e.g. %s_Overview or %s_NewEdit" % (entity, entity, entity)))
    return violations
