# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS006"
RULE_NAME = "KnownFlowPrefix"
DESCRIPTION = "A microflow or nanoflow prefix is one from our conventions (no SUB_, DS_, IVK_ and the like); sub-flows have no prefix"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

# The prefixes in rules/mendix-conventions.md. Override in
# .claude/lint-config.yaml under GBS006 -> options -> prefixes.
KNOWN = [
    "ACT_", "DSS_", "DSL_", "VAL_", "OEN_", "OCH_", "OLE_", "CAL_",
    "BCO_", "ACO_", "BCR_", "ACR_", "BDE_", "ADE_", "BRO_", "ARO_",
    "SCE_", "TEST_", "UT_", "WFA_", "WFS_", "WFC_",
    "CWS_", "CRS_", "PWS_", "PRS_", "POS_", "DCM_",
    "ASU_", "BSD_", "HCH_", "DLM_",
]

# Something that looks like a prefix: 2 to 5 capitals and an underscore.
PREFIX = "^([A-Z]{2,5})_"

def check():
    known = get_list_option("prefixes", KNOWN)
    violations = []
    for m in microflows():
        if m.excluded or m.microflow_type == "RULE":
            continue
        if not matches(m.name, PREFIX):
            continue
        prefix = m.name.split("_", 1)[0] + "_"
        if prefix in known:
            continue
        violations.append(violation(
            message = "%s '%s' uses prefix %s, which is not in our conventions" % (
                m.document_noun_title, m.name, prefix),
            location = location(
                module = m.module_name,
                document_type = m.document_noun_title,
                document_name = m.name,
            ),
            suggestion = "Use a prefix from the conventions, or drop it if this is a sub-flow",
        ))
    return violations
