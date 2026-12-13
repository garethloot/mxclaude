# Central rule from mxclaude. Copied into .claude/lint-rules/ by the mxclaude plugin.
# Edit it in the mxclaude repo, not in a project.

RULE_ID = "GBS002"
RULE_NAME = "EntityFolderName"
DESCRIPTION = "A module's top-level folders, and the folders in 'Unit Tests', are named after an entity in that module, or '_<OtherModule> <Entity>' for an entity in another module (or are Flows, Pages, Resources, Unit Tests)"
CATEGORY = "naming"
SEVERITY = "warning"            # error, warning, info or hint

# Top-level folders that are not entity folders. Override in
# .claude/lint-config.yaml under GBS002 -> options -> reserved_folders.
RESERVED = ["Flows", "Pages", "Resources", "Unit Tests"]
UNIT_TESTS = "Unit Tests"

def foreign_entity(name):
    """For a folder named '_<Module> <Entity>': (module, entity). Otherwise None."""
    if not name.startswith("_") or " " not in name:
        return None
    return name[1:].split(" ", 1)

def check():
    reserved = get_list_option("reserved_folders", RESERVED)

    entity_names = {}           # module name -> {entity name: True}
    for e in entities():
        entity_names.setdefault(e.module_name, {})[e.name] = True

    violations = []
    for f in folders():
        if f.depth == 1:
            if f.name in reserved:
                continue
            where = "a top-level folder"
        elif f.depth == 2 and f.parent_path == UNIT_TESTS:
            where = "a folder in '%s'" % UNIT_TESTS
        else:
            continue
        if f.name in entity_names.get(f.module_name, {}):
            continue
        foreign = foreign_entity(f.name)
        if foreign != None:
            module, entity = foreign[0], foreign[1]
            # Lint may not see entities of some modules (marketplace modules):
            # only flag a missing entity in a module it knows.
            if entity in entity_names.get(module, {}) or module not in entity_names:
                continue
            violations.append(violation(
                message = "Folder '%s' in module %s is for entity %s.%s, which does not exist" % (
                    f.path, f.module_name, module, entity),
                location = location(
                    module = f.module_name,
                    document_type = "folder",
                    document_name = f.path,
                ),
                suggestion = "Name it '_<OtherModule> <Entity>' after an existing entity, e.g. '_Administration Account'",
            ))
            continue
        violations.append(violation(
            message = "Folder '%s' in module %s is %s but no entity in %s is called '%s'" % (
                f.path, f.module_name, where, f.module_name, f.name),
            location = location(
                module = f.module_name,
                document_type = "folder",
                document_name = f.path,
            ),
            suggestion = "Rename the folder to the entity it belongs to ('_<OtherModule> <Entity>' for an entity in another module), or move its contents to Flows, Pages or Resources",
        ))
    return violations
