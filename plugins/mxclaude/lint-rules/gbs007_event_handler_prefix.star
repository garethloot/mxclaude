# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS007"
RULE_NAME = "EventHandlerPrefix"
DESCRIPTION = "An entity event handler is named for its event and entity: BCO_/ACO_/BCR_/ACR_/BDE_/ADE_/BRO_/ARO_ followed by the entity name"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

MOMENT = {"Before": "B", "After": "A"}
EVENT = {"Commit": "CO", "Create": "CR", "Delete": "DE", "RollBack": "RO"}

def check():
    violations = []
    for h in entity_event_handlers():
        if h.microflow == "" or h.moment not in MOMENT or h.event not in EVENT:
            continue
        prefix = MOMENT[h.moment] + EVENT[h.event] + "_"
        flow = h.microflow.split(".")[-1]
        entity = h.entity.split(".")[-1]
        if flow.startswith(prefix + entity):
            rest = flow[len(prefix + entity):]
            if rest == "" or rest.startswith("_"):
                continue
        violations.append(violation(
            message = "'%s' handles %s %s of %s, so its name should start with %s%s" % (
                flow, h.moment.lower(), h.event.lower(), entity, prefix, entity),
            location = location(
                module = h.microflow.split(".")[0],
                document_type = "Microflow",
                document_name = flow,
            ),
            suggestion = "Rename to %s%s or %s%s_<Purpose>" % (prefix, entity, prefix, entity),
        ))
    return violations
