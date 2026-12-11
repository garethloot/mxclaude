# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS008"
RULE_NAME = "ScheduledEventName"
DESCRIPTION = "A scheduled event starts with SCE_ and has the same name as the microflow it runs"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

def check():
    violations = []
    for s in scheduled_events():
        flow = s.microflow_name.split(".")[-1] if s.microflow_name else ""
        problems = []
        if not s.name.startswith("SCE_"):
            problems.append("should start with SCE_")
        if flow != "" and flow != s.name:
            problems.append("should have the same name as its microflow '%s'" % flow)
        if not problems:
            continue
        violations.append(violation(
            message = "Scheduled event '%s' %s" % (s.name, " and ".join(problems)),
            location = location(
                module = s.module_name,
                document_type = "scheduled_event",
                document_name = s.name,
            ),
            suggestion = "Name the event and its microflow SCE_<Purpose>",
        ))
    return violations
