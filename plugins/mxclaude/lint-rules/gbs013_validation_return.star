# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS013"
RULE_NAME = "ValidationReturn"
DESCRIPTION = "A VAL_ validation flow returns a Boolean (named IsValid; mxcli lint cannot see the return variable name, so only the type is checked)"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE":
            continue
        if not m.name.startswith("VAL_") or m.return_type == "Boolean":
            continue
        violations.append(violation(
            message = "%s '%s' starts with VAL_ but returns '%s' instead of a Boolean" % (
                m.document_noun_title, m.name, m.return_type or "nothing"),
            location = location(
                module = m.module_name,
                document_type = m.document_noun_title,
                document_name = m.name,
            ),
            suggestion = "Return a Boolean named IsValid (returns Boolean as $IsValid), or drop the VAL_ prefix if this is not a validation",
        ))
    return violations
