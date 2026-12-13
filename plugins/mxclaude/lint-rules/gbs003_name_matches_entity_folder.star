# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS003"
RULE_NAME = "NameMatchesEntityFolder"
DESCRIPTION = "In an entity folder, the part of a document's name after its prefix starts with that entity (ACT_Customer_Save in Customer/)"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

UNIT_TESTS = "Unit Tests"

# A prefix is 2 to 5 capitals followed by an underscore: ACT_, DSS_, BCO_, TEST_.
PREFIX = "^[A-Z]{2,5}_"

def folder_entity(name, entities_in_module):
    """The entity a folder is named after: '<Entity>', or '_<OtherModule> <Entity>'."""
    if name in entities_in_module:
        return name
    if name.startswith("_") and " " in name:
        return name.split(" ", 1)[1]
    return None

def entity_folder(segments, entities_in_module):
    """The entity a document's folder belongs to, or None."""
    if len(segments) >= 2 and segments[0] == UNIT_TESTS:
        return folder_entity(segments[1], entities_in_module)
    if len(segments) >= 1:
        return folder_entity(segments[0], entities_in_module)
    return None

def check():
    entity_names = {}           # module name -> {entity name: True}
    for e in entities():
        entity_names.setdefault(e.module_name, {})[e.name] = True

    violations = []
    for d in documents():
        if d.folder == "" or not matches(d.name, PREFIX):
            continue
        entity = entity_folder(d.folder.split("/"), entity_names.get(d.module_name, {}))
        if entity == None:
            continue
        prefix, rest = d.name.split("_", 1)
        if rest == entity or rest.startswith(entity + "_"):
            continue
        violations.append(violation(
            message = "'%s' is in the %s folder, so its name should be %s_%s_..." % (
                d.name, entity, prefix, entity),
            location = location(
                module = d.module_name,
                document_type = d.kind.lower(),
                document_name = d.name,
            ),
            suggestion = "Rename to %s_%s_<Operation>, or move it to the folder of the entity it belongs to" % (prefix, entity),
        ))
    return violations
