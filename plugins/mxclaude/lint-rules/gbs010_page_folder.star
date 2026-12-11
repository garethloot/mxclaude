# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS010"
RULE_NAME = "PageFolder"
DESCRIPTION = "Pages and snippets sit in a Pages folder: <Entity>/Pages, or Pages at module level when not tied to one entity"
CATEGORY = "structure"
SEVERITY = "warning"            # error, warning, info or hint

WANTED = "Pages"

def in_pages_folder(folder):
    return folder == WANTED or folder.endswith("/" + WANTED)

def check():
    violations = []
    for kind, docs in [("Page", pages()), ("Snippet", snippets())]:
        for d in docs:
            if in_pages_folder(d.folder):
                continue
            violations.append(violation(
                message = "%s '%s' belongs in a '%s' folder, but it is in '%s'" % (
                    kind, d.name, WANTED, d.folder or "(module root)"),
                location = location(
                    module = d.module_name,
                    document_type = kind,
                    document_name = d.name,
                ),
                suggestion = "Move it to <Entity>/Pages, or to Pages at module level when it is not tied to one entity",
            ))
    return violations
