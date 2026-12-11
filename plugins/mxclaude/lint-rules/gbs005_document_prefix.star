# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS005"
RULE_NAME = "DocumentPrefix"
DESCRIPTION = "Snippets start with SNI_, enumerations with ENU_, import/export mappings with IMM_/EXM_, JSON structures with JSN_, Java actions with JAA_, JavaScript actions with JSA_, layouts with Responsive_/Tablet_/Phone_/NativePhone_/Popup_/Atlas_"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

# Document kind (as documents() reports it) -> allowed prefixes.
PREFIXES = {
    "SNIPPET": ["SNI_"],
    "ENUMERATION": ["ENU_"],
    "IMPORT_MAPPING": ["IMM_"],
    "EXPORT_MAPPING": ["EXM_"],
    "JSON_STRUCTURE": ["JSN_"],
    "JAVA_ACTION": ["JAA_"],
    "JAVASCRIPT_ACTION": ["JSA_"],
    "LAYOUT": ["Responsive_", "Tablet_", "Phone_", "NativePhone_", "Popup_", "Atlas_"],
}

NOUNS = {
    "SNIPPET": "Snippet",
    "ENUMERATION": "Enumeration",
    "IMPORT_MAPPING": "Import mapping",
    "EXPORT_MAPPING": "Export mapping",
    "JSON_STRUCTURE": "JSON structure",
    "JAVA_ACTION": "Java action",
    "JAVASCRIPT_ACTION": "JavaScript action",
    "LAYOUT": "Layout",
}

# Something that already looks like a prefix: 2 to 5 letters, then an underscore.
WRONG_PREFIX = "^[A-Za-z]{2,5}_"

def check():
    violations = []
    for d in documents():
        allowed = PREFIXES.get(d.kind)
        if allowed == None:
            continue
        ok = False
        for p in allowed:
            if d.name.startswith(p):
                ok = True
                break
        if ok:
            continue
        noun = NOUNS.get(d.kind, d.kind.lower().replace("_", " "))
        # Drop a wrong prefix (JON_Order -> Order) before suggesting the right one.
        base = d.name
        if matches(base, WRONG_PREFIX):
            base = base.split("_", 1)[1]
        violations.append(violation(
            message = "%s '%s' should start with %s" % (noun, d.name, " or ".join(allowed)),
            location = location(
                module = d.module_name,
                document_type = d.kind.lower(),
                document_name = d.name,
            ),
            suggestion = "Rename to %s%s" % (allowed[0], base) if len(allowed) == 1 else "Rename it with one of: %s" % ", ".join(allowed),
        ))
    return violations
