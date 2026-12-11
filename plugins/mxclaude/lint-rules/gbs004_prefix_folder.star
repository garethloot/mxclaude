# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS004"
RULE_NAME = "PrefixFolder"
DESCRIPTION = "A flow sits in the folder its prefix asks for: ACT_ in Flows/ACT, DSS_/DSL_ in Flows/DS, OEN_/OCH_/OLE_ in Flows/UIEvents, entity events in Flows/Events, unit tests in Unit Test Flows, sub-flows directly in Flows"
CATEGORY = "structure"
SEVERITY = "warning"            # error, warning, info or hint

# Prefix -> the path the flow's folder must end with.
FOLDER_FOR_PREFIX = {
    "ACT_": "Flows/ACT",
    "DSS_": "Flows/DS",
    "DSL_": "Flows/DS",
    "OEN_": "Flows/UIEvents",
    "OCH_": "Flows/UIEvents",
    "OLE_": "Flows/UIEvents",
    "BCO_": "Flows/Events",
    "ACO_": "Flows/Events",
    "BCR_": "Flows/Events",
    "ACR_": "Flows/Events",
    "BDE_": "Flows/Events",
    "ADE_": "Flows/Events",
    "BRO_": "Flows/Events",
    "ARO_": "Flows/Events",
    "TEST_": "Unit Test Flows",
    "UT_": "Unit Test Flows",
}

# Flows without a prefix are sub-flows and sit directly in a Flows folder,
# except these app-level flows.
APP_FLOWS = ["AfterStartUp", "BeforeShutDown", "HealthCheck"]
PREFIX = "^[A-Z]{2,5}_"

def ends_with_path(folder, tail):
    return folder == tail or folder.endswith("/" + tail)

def check():
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE":
            continue

        wanted = None
        for prefix, tail in FOLDER_FOR_PREFIX.items():
            if m.name.startswith(prefix):
                wanted = tail
                why = "starts with %s" % prefix
                break
        if wanted == None:
            if matches(m.name, PREFIX) or m.name in APP_FLOWS:
                continue        # another prefix: no folder rule for it (yet)
            wanted = "Flows"
            why = "has no prefix, so it is a sub-flow"

        if ends_with_path(m.folder, wanted):
            continue
        violations.append(violation(
            message = "%s '%s' %s and belongs in a '%s' folder, but it is in '%s'" % (
                m.document_noun_title, m.name, why, wanted, m.folder or "(module root)"),
            location = location(
                module = m.module_name,
                document_type = m.document_noun_title,
                document_name = m.name,
            ),
            suggestion = "Move it to <Entity>/%s, or to %s at module level when it is not tied to one entity" % (wanted, wanted),
        ))
    return violations
