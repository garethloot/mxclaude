# Building back-office pages with the Studio Pro page tools

Part of the `mxc-backoffice` skill, from the central mxclaude repo
(`plugins/mxbackoffice/`). Edit it there. These notes come from building
these pages with Claude.

Read the `mendix://studio-pro/system-prompt` resource of the
`mendix-studio-pro` server before the first page write.

## Which tool

* mxcli MDL can't fully build these pages. Build and change them with the
  Studio Pro MCP page tools (`pg_read_page`, `pg_patch_page`), and check them
  with `check-errors` (through `lisp_run_script`).
* Neither mxcli nor the page tools can create a page from a page template.
  Read the template and copy its structure, captions, icons and design
  properties.
* `mxcli describe page` doesn't show title overrides, or the conditions
  behind `Editable: Conditional` and button visibility. Read those with
  `pg_read_page`.

## Patching

* `pg_patch_page` supports only `add`, `remove` and `replace`, not `move`.
  To move a widget, remove it and add it again in its new place.
* Moving or recreating a widget, in Studio Pro or with the tools, drops its
  conditional visibility. After you move a widget, check its visibility
  again.
* Replacing `/widgets` on a page keeps the content of placeholders that are
  no longer in the JSON. If the layout has lost a placeholder, `check-errors`
  reports "The selected placeholder ... no longer exists". To fix it, get the
  id of the old `LayoutCallArgument` from
  `(read (Pages$Page Module.Page :depth 2))`. Then remove it with
  `(update Pages$Page Module.Page ((remove (id "<argument id>"))))`.

## Page links

* A data grid's row click passes `$currentObject` by itself. The page
  mapping then only needs `DetailViewMode`.
* The title override goes in `.../pageSettings/titleOverride`:

  ```json
  {"$Type":"Microflows$TextTemplate","arguments":[{"$Type":"Microflows$TemplateArgument","expression":"$currentObject/Name"}],"t:text":"{1}"}
  ```

  Use `$<Entity>/Name` instead of `$currentObject/Name` for the Edit
  button.

## Conditional visibility and editability on `$DetailViewMode`

Button visibility goes in `conditionalVisibilitySettings`. This example
shows a button in ViewMode only, as the Edit button and the related-entity
links are:

```json
{"$Type":"Pages$ConditionalVisibilitySettings","conditions":[{"$Type":"Enumerations$Condition","attributeValue":"NewMode","editableVisible":false},{"$Type":"Enumerations$Condition","attributeValue":"ViewMode","editableVisible":true},{"$Type":"Enumerations$Condition","attributeValue":"EditMode","editableVisible":false},{"$Type":"Enumerations$Condition","attributeValue":"(empty)","editableVisible":false}],"sourceVariable":{"$Type":"Pages$PageVariable","pageParameter":"DetailViewMode","useAllPages":false},"moduleRoles":[],"ignoreSecurity":false}
```

Set `editableVisible` for each mode as the page spec in
[pages.md](pages.md) says.

For the data view's editability, set `"editability":"Conditional"` and put
a `Pages$ConditionalEditabilitySettings` in `conditionalEditabilitySettings`.
It takes the same `conditions` and `sourceVariable`, without `moduleRoles`
and `ignoreSecurity`. For the data view: NewMode true, ViewMode false,
EditMode true, (empty) false.
