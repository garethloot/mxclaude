# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS004"
RULE_NAME = "PrefixFolder"
DESCRIPTION = "A flow sits in the folder its prefix asks for: ACT_ in Flows/ACT, DSS_/DSL_ in Flows/DS, VAL_ in Flows/VAL, CAL_ in Flows/CAL, OEN_/OCH_/OLE_/DLM_ in Flows/UIEvents, entity events and SCE_ in Flows/Events, WFA_/WFS_/WFC_/DCM_ in Flows/Workflow, CWS_/CRS_/PWS_/PRS_/POS_ in Flows/Integration, app-level flows and their ASU_/BSD_/HCH_ sub-flows in Flows/App, unit tests in Unit Test Flows, sub-flows directly in Flows. A Flows folder with 10 flows or fewer may keep them all directly in Flows"
CATEGORY = "structure"
SEVERITY = "warning"            # error, warning, info or hint

# Prefix -> the path the flow's folder must end with.
FOLDER_FOR_PREFIX = {
    "ACT_": "Flows/ACT",
    "DSS_": "Flows/DS",
    "DSL_": "Flows/DS",
    "VAL_": "Flows/VAL",
    "CAL_": "Flows/CAL",
    "OEN_": "Flows/UIEvents",
    "OCH_": "Flows/UIEvents",
    "OLE_": "Flows/UIEvents",
    "DLM_": "Flows/UIEvents",
    "BCO_": "Flows/Events",
    "ACO_": "Flows/Events",
    "BCR_": "Flows/Events",
    "ACR_": "Flows/Events",
    "BDE_": "Flows/Events",
    "ADE_": "Flows/Events",
    "BRO_": "Flows/Events",
    "ARO_": "Flows/Events",
    "SCE_": "Flows/Events",
    "WFA_": "Flows/Workflow",
    "WFS_": "Flows/Workflow",
    "WFC_": "Flows/Workflow",
    "DCM_": "Flows/Workflow",
    "CWS_": "Flows/Integration",
    "CRS_": "Flows/Integration",
    "PWS_": "Flows/Integration",
    "PRS_": "Flows/Integration",
    "POS_": "Flows/Integration",
    "ASU_": "Flows/App",
    "BSD_": "Flows/App",
    "HCH_": "Flows/App",
    "TEST_": "Unit Test Flows",
    "UT_": "Unit Test Flows",
}

# Flows without a prefix are sub-flows and sit directly in a Flows folder,
# except these app-level flows, which sit in Flows/App.
APP_FLOWS = ["AfterStartUp", "BeforeShutDown", "HealthCheck"]
PREFIX = "^[A-Z]{2,5}_"

# A Flows folder with at most this many flows, subfolders included, doesn't
# need subfolders. Override in .claude/lint-config.yaml under GBS004 ->
# options -> max_flat_flows; 0 always requires the subfolders.
MAX_FLAT_FLOWS = 10

def ends_with_path(folder, tail):
    return folder == tail or folder.endswith("/" + tail)

def flows_root(folder):
    """The path up to and including the Flows folder, or None."""
    segments = folder.split("/")
    if "Flows" not in segments:
        return None
    return "/".join(segments[:segments.index("Flows") + 1])

def check():
    max_flat = get_option("max_flat_flows", MAX_FLAT_FLOWS)
    counts = {}         # (module, Flows folder) -> number of flows in it
    for m in microflows():
        root = flows_root(m.folder)
        if root != None and not m.excluded and m.microflow_type != "RULE":
            key = (m.module_name, root)
            counts[key] = counts.get(key, 0) + 1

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
            if matches(m.name, PREFIX):
                continue        # unknown prefix: GBS006 reports it
            if m.name in APP_FLOWS:
                wanted = "Flows/App"
                why = "is an app-level flow"
            else:
                wanted = "Flows"
                why = "has no prefix, so it is a sub-flow"

        if ends_with_path(m.folder, wanted):
            continue
        if wanted.startswith("Flows/") and ends_with_path(m.folder, "Flows"):
            root = flows_root(m.folder)
            count = counts[(m.module_name, root)]
            if count <= max_flat:
                continue        # small enough to do without subfolders
            why += " (%s has %d flows, more than %d)" % (root, count, max_flat)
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
