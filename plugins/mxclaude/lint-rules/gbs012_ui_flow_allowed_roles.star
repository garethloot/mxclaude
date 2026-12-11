# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS012"
RULE_NAME = "UiFlowAllowedRoles"
DESCRIPTION = "A microflow or nanoflow the UI calls (ACT_, DSS_, DSL_, OEN_, OCH_, OLE_) has at least one allowed role"
CATEGORY = "security"
SEVERITY = "warning"            # error, warning, info or hint

# The UI-facing prefixes in rules/mendix-conventions.md. Override in
# .claude/lint-config.yaml under GBS012 -> options -> prefixes.
UI_PREFIXES = ["ACT_", "DSS_", "DSL_", "OEN_", "OCH_", "OLE_"]

def check():
    prefixes = get_list_option("prefixes", UI_PREFIXES)

    # Flows with at least one EXECUTE grant.
    allowed = {}
    for p in permissions():
        if p.element_type in ("MICROFLOW", "NANOFLOW") and p.access_type == "EXECUTE":
            allowed[p.element_name] = True

    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE":
            continue
        has_prefix = False
        for prefix in prefixes:
            if m.name.startswith(prefix):
                has_prefix = True
                break
        if not has_prefix or m.qualified_name in allowed:
            continue
        violations.append(violation(
            message = "%s '%s' is called from the UI but has no allowed roles" % (
                m.document_noun_title, m.name),
            location = location(
                module = m.module_name,
                document_type = m.document_noun_title,
                document_name = m.name,
            ),
            suggestion = "Grant execute to the module roles that use it",
        ))
    return violations
