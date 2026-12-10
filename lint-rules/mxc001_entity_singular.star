# Central rule from mxclaude. Linked into .claude/lint-rules/ by scripts/link.*
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "MXC001"
RULE_NAME = "EntitySingular"
DESCRIPTION = "Entity names are singular (Customer, not Customers)"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

# Names that end in "s" but are singular.
ALLOWED = ["Status", "Address", "Process", "Class", "Access", "Business", "Settings", "News"]

def check():
    violations = []
    for entity in entities():
        name = entity.name
        if name in ALLOWED:
            continue
        if name.endswith("s") and not name.endswith("ss"):
            violations.append(violation(
                message = "Entity '%s' looks plural" % name,
                location = location(
                    module = entity.module_name,
                    document_type = "entity",
                    document_name = name,
                ),
                suggestion = "Rename to %s" % name[:-1],
            ))
    return violations
