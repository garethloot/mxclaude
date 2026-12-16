---
name: mxc-backoffice
description: Build or fix the back office (admin screens) for a Mendix entity, using the app's Backoffice module. Use when the user asks for a back office, admin pages, or overview, new, edit or detail pages for an entity, or asks to bring an entity's pages in line with the back-office setup.
---

# Back office for an entity

This skill comes from the central mxclaude repo (`plugins/mxbackoffice/`).
Edit it there, not in the project.

It builds the admin screens for one entity `<Module>.<Entity>`: list, view,
create, edit and delete. It builds on the mxclaude plugin. That plugin's
naming and folders (`mendix-conventions`), its `mendix-validation-flows`
rule, and its change skills (`mxc-change-studio`, `mxc-change-mxcli`) still
apply. If those rules are not in your context, tell the user that this skill
expects the mxclaude plugin to be installed too.

## 0. Check the prerequisites, and stop if one is missing

The skill depends on a `Backoffice` module in the app. The plugin can't ship
a Mendix module, so check for it first:

```
mxcli -p <App>.mpr -c "select ObjectType, QualifiedName from catalog.objects where ModuleName = 'Backoffice';"
mxcli -p <App>.mpr -c "describe enumeration Backoffice.ENU_DetailView_Mode;"
grep -nE "backoffice-detailview|detailview-form|detailview-grid" themesource/backoffice/web/main.scss
```

All of these must exist:

| Kind | Name |
| --- | --- |
| Layout | `Responsive_Backoffice` (sidebar master layout) |
| Layout | `Responsive_Backoffice_DataView` (overview pages; placeholders `Main`, `Buttons`) |
| Layout | `Responsive_Backoffice_DetailView` (popup detail page; placeholders `Main`, `Extra`; its top bar has a back button and the title) |
| Page template | `Responsive_Backoffice_Overview` |
| Page template | `Popup_Backoffice_NewEdit` |
| Enumeration | `ENU_DetailView_Mode` with `NewMode`, `ViewMode`, `EditMode` |
| Theme classes in `themesource/backoffice/web/main.scss` | `backoffice-detailview`, `detailview-form`, `detailview-grid` |

If anything is missing, stop. Tell the user exactly what is missing and that
the `Backoffice` module has to be added to the app first. Don't build
substitute layouts, templates, enumerations or styles.

## 1. Find a reference back office in the project

Look for an entity that already has a complete back office: an
`<Entity>_BOF_Overview`, an `<Entity>_BOF_NewEdit`, a `VAL_<Entity>`, and
either a `BCO_<Entity>` or `ACT_<Entity>_` flows (see step 5).

```
mxcli -p <App>.mpr -c "select ObjectType, QualifiedName from catalog.objects where Name like '%_BOF_%';"
```

Read it before you build, and copy what it does. Read its pages with
`pg_read_page`, because `mxcli describe page` leaves out title overrides and
conditions (see [references/page-tools.md](references/page-tools.md)). Where
it differs from this skill, follow the project, and mention the difference to
the user. If there is none, follow this skill on its own.

> **Example (from the app these conventions come from).** The `Exercises`
> module has `Exercise_BOF_Overview`, `Exercise_BOF_NewEdit`, `VAL_Exercise`
> and `BCO_Exercise`. In the `Categories` module, `Category_BOF_NewEdit` has
> a "Subcategories" button that opens `SubCategory_BOF_Overview` filtered on
> that category. That is the pattern for links to related entities.

## 2. Pick the route

Pages are built with Studio Pro's page tools, so **the app must be open in
Studio Pro** for step 6. Make the other changes (domain model, flows,
security, navigation) the way the mendix-workflow rule says for the current
route. If Studio Pro is closed when you reach the pages, ask the user to
open it.

## 3. Domain model

* Put required and unique checks on the entity as validation rules, each
  with a message (`'Name is required.'`, `'A <entity> with this name already
  exists.'`).
* Every other check goes in the VAL_ flow (step 4).

## 4. Validation

`VAL_<Entity>($<Entity>) : Boolean` in `<Entity>/Flows/VAL`, called from the
`BCO_` event or from the `ACT_` flows (step 5), built to the
`mendix-validation-flows` rule from the mxclaude plugin, with its snippet
`snippets/val.mdl` in that plugin. In short:

* `$IsValid` starts as true.
* There is one decision per rule. The false branch sets
  `$IsValid = false` and shows validation feedback.
* All checks run, then there is one `return $IsValid`.

## 5. Buttons and who calls VAL_

Pick one route per entity, and tell the user which one and why. Never use
both on one entity: `VAL_` would run twice, and the BCO_ would block the
ACT_'s own commit with the same messages.

### Route A (default): default buttons and a BCO_ event

Use the default button actions whenever they do the whole job:

| Button | Default action |
| --- | --- |
| New | create object, then show page |
| Save | save changes, close page |
| Cancel | cancel changes, close page |
| Delete | delete, close page |

* Create `BCO_<Entity>($<Entity>) : Boolean` in `<Entity>/Flows/Events`. It
  does only one thing: `$IsValid = call microflow VAL_<Entity>`, then
  `return $IsValid`. Use mxclaude's `snippets/bco.mdl`.
* Register it on the entity as **before commit**. Pass the event object, and
  set **raise error = false**. With raise error on, a failed check shows an
  error dialog instead of the field messages.
* Don't add ACT_ flows for save, create or delete. The BCO validates every
  commit path, including commits from other microflows. This breaks CONV016
  ("no event handlers") on purpose.

### Route B: ACT_ flows that call VAL_ themselves

Use this only when a default action can't do the job, for example when:

* saving must do more than commit this one object: set derived or audit
  fields, commit related objects, change a status, or call another flow or
  an integration;
* creating needs set-up the create-object action can't do, such as defaults
  that depend on other data;
* deleting needs a check first, or has to clean up related data that delete
  behaviour on the association can't handle.

Only replace the buttons that need it. Keep the default action for the
others (a plain Delete can stay a delete button, and Cancel stays
"cancel changes").

* Build the flows from mxclaude's `snippets/act.mdl`, in
  `<Entity>/Flows/ACT`: `ACT_<Entity>_Save`, `ACT_<Entity>_New`,
  `ACT_<Entity>_Delete`, as needed.
* **`ACT_<Entity>_Save($<Entity>)`**:
  1. First action: `$IsValid = call microflow VAL_<Entity>($<Entity>)`.
  2. Decision `$IsValid` ("Valid?"). false: end the flow, commit nothing,
     and leave the page open, so the user sees the field messages.
  3. true: the extra logic, then commit `$<Entity>` (and the related
     objects), then close the page.
* Any other ACT_ that changes and commits the entity also calls `VAL_`
  first, the same way.
* **No `BCO_<Entity>`.** If the entity has one, remove the event handler
  and the flow, and tell the user. Then CONV016 doesn't fire for this
  entity. Every flow that commits the entity is now responsible for calling
  `VAL_`, so check the other commits of this entity in the module and tell
  the user about any that skip it.
* The required and unique validation rules on the entity still run on
  every commit.

## 6. Pages

Put both pages in `<Entity>/Pages`, named `<Entity>_BOF_<Rest>`. Lint rule
BOF001 checks the names of pages that use the back-office layouts.

| Page | Layout | Template |
| --- | --- | --- |
| `<Entity>_BOF_NewEdit` | `Responsive_Backoffice_DetailView` | `Popup_Backoffice_NewEdit` |
| `<Entity>_BOF_Overview` | `Responsive_Backoffice_DataView` | `Responsive_Backoffice_Overview` |

Build the NewEdit page first, because the overview opens it.

* **What goes on them:** [references/pages.md](references/pages.md) has
  both page specs, the links to related entities, and the table of how each
  caller opens the detail page.
* **How to build them:** [references/page-tools.md](references/page-tools.md)
  covers the page tools, their limits, and the JSON for title overrides and
  conditional visibility and editability.

**Templates.** In Studio Pro, a person creates a BOF page from its template.
Neither mxcli nor the page tools can do that. Read the template first: it is
the source for structure, captions, icons and design properties. This skill
is the source for behaviour. A template has no page parameters, so it can't
hold anything that depends on `$DetailViewMode`. After you copy a template's
structure, always add:

* the `$DetailViewMode` parameter
* conditional editability and visibility
* the `detailview-form` class
* the title overrides
* data sources, columns and page links

## 7. Navigation

Add a menu item to the responsive profile: show page `<Entity>_BOF_Overview`,
with an icon and the plural caption. Child entities that are reached through a
link on their parent's detail page don't need their own menu item.

## 8. Security

* Give the back-office module role (usually the module's `Administrator`)
  create and delete rights, plus read/write on every attribute and
  association the pages show.
  * Without the delete right, the Delete button fails.
* Other roles (such as `User`) get read access at most, and no access to the
  BOF pages.
* Only the back-office role may open the two BOF pages, and only that role
  sees the menu item.
  * A role that can see the menu item must be able to open the page.
* `VAL_` and `BCO_` flows need no grants. Event handlers and sub-microflows
  don't check them.
* On route B, grant every `ACT_` flow to the back-office role only. The UI
  calls them, so they need a role (GBS012).

## 9. Check before you report done

Work through [references/checklist.md](references/checklist.md): run
`check-errors`, lint (with its expected findings), and test in the running app.
