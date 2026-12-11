# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS009"
RULE_NAME = "DataSourceReturn"
DESCRIPTION = "A DSL_ data source returns a list and a DSS_ data source returns a single object"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

def is_list(return_type):
    return return_type.lower().startswith("list")

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE":
            continue
        if m.name.startswith("DSL_") and not is_list(m.return_type):
            problem = "starts with DSL_ but does not return a list"
            fix = "Return a list, or rename it to DSS_ if it returns one object"
        elif m.name.startswith("DSS_") and (is_list(m.return_type) or m.return_type in ["", "Void", "Nothing"]):
            problem = "starts with DSS_ but does not return a single object"
            fix = "Return one object, or rename it to DSL_ if it returns a list"
        else:
            continue
        violations.append(violation(
            message = "%s '%s' %s (it returns '%s')" % (
                m.document_noun_title, m.name, problem, m.return_type or "nothing"),
            location = location(
                module = m.module_name,
                document_type = m.document_noun_title,
                document_name = m.name,
            ),
            suggestion = fix,
        ))
    return violations
