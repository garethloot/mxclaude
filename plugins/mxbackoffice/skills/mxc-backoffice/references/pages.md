# Back-office page specs

Part of the `mxc-backoffice` skill, from the central mxclaude repo
(`plugins/mxbackoffice/`). Edit it there.

`<Name>` below stands for the entity's main attribute, usually `Name`.
`Backoffice.ENU_DetailView_Mode` is shortened to `<Mode>`.

## `<Entity>_BOF_NewEdit`

Layout `Responsive_Backoffice_DetailView`, template `Popup_Backoffice_NewEdit`.
One page handles new, view and edit.

* Title: the entity name (`Customer`). Callers override it with the object's
  name.
* Parameters, both required: `$<Entity>`, and
  `$DetailViewMode: Enumeration(Backoffice.ENU_DetailView_Mode)`.
* `Main`: one data view on `$<Entity>`, **directly in `Main`**, with no
  layout grid around it, because the layout provides the grid. Lint MPR010
  ("not inside a layout grid") is expected on these pages.
  * Class `detailview-form`, `FormOrientation: Vertical`,
    `ReadOnlyStyle: Control`, `ShowFooter: true`.
  * Editable: **Conditional** on `$DetailViewMode`. NewMode yes, ViewMode no,
    EditMode yes, (empty) no.
  * Inside: one input per attribute. Use a text box for a string, a check
    box for a Boolean, and a combo box for a parent association.
  * After the inputs: one button per related entity, typically the entity's
    children (see "Links to related entities").
  * Footer: a **Delete** button.
    * Danger, icon `Atlas_Core.Atlas.trash-can`, action delete, close page.
      On route B with an `ACT_<Entity>_Delete`: call that microflow instead.
    * Visible on `$DetailViewMode`: NewMode no, ViewMode yes, EditMode yes,
      (empty) no.
* `Extra` (the top bar), in this order:
  * **Save**: Primary, save changes, close page. On route B: call microflow
    `ACT_<Entity>_Save($<Entity>)`, which validates, commits and closes the
    page itself.
    * Visible: NewMode yes, ViewMode no, EditMode yes, (empty) no.
  * **Edit**: Primary, icon `Atlas_Core.Atlas.pencil`.
    * Action: show page
      `<Entity>_BOF_NewEdit(<Entity> = $<Entity>, DetailViewMode = <Mode>.EditMode)`,
      closing 1 page, with title override `{1}` and argument
      `$<Entity>/<Name>`.
    * Visible: NewMode no, ViewMode yes, EditMode no, (empty) no.
  * No Cancel button: the layout's back button closes the overlay.

### Links to related entities

Put one button per related entity in the data view, after the inputs:

* Default style, an icon from `Atlas_Core.Atlas`, design property
  `Full width` on.
* Action: show page `<Related>_BOF_Overview(<Entity> = $<Entity>)`, closing 1
  page. See "Opened from a parent's detail page" below.
* Caption: the related entity in the plural (`Orders`).
* Visible on `$DetailViewMode`: NewMode no, ViewMode yes, EditMode no,
  (empty) no.
  * In new mode the object isn't saved yet, so the related list would be
    empty.
  * In edit mode the link would close the page and throw away unsaved edits
    without a warning.

## `<Entity>_BOF_Overview`

Layout `Responsive_Backoffice_DataView`, template
`Responsive_Backoffice_Overview`.

* Title: the entity name in the plural (`Customers`).
* `Main`: one Data grid 2.
  * Data source: database `<Module>.<Entity>`, sorted on `<Name>`.
  * Selection: Multi. Paging position: both.
  * Design properties `Hover` and `Backoffice` on. With an on-click action,
    `Backoffice` draws a chevron at the end of each row.
  * **On click: show page `<Entity>_BOF_NewEdit`** with
    `DetailViewMode = <Mode>.ViewMode`. The grid passes `$currentObject`
    itself.
    * Title override: `{1}` with argument `$currentObject/<Name>`.
    * Never use "create object" here. It opens an empty new object
      instead of the row.
  * Control bar: a text filter on `<Name>` (`placeholder 'Search'`, with a
    screen-reader caption).
  * Empty placeholder: a dynamic text, such as `'No customers yet'`.
  * One column per attribute, each with a filter: a text filter for a
    string, a drop-down filter for a Boolean or an enumeration. The
    `<Name>` column can't be hidden.
  * One column per parent association (`<Child>_<Parent>/<Name>`), with a
    drop-down filter on the association.
* `Buttons`: a **New** button. Primary, icon `Atlas_Core.Atlas.add`. Action:
  create object `<Module>.<Entity>`, then show page `<Entity>_BOF_NewEdit`
  with `DetailViewMode = <Mode>.NewMode`. No title override: a new object has
  no name yet. On route B with an `ACT_<Entity>_New`: call that microflow; it
  creates the object and opens the page in `NewMode`.

The default actions are the norm. A button calls an `ACT_` flow only on
route B (SKILL.md step 5), and only when its default action can't do the
job.

**Opened from a parent's detail page:** give the overview an optional
parameter `$<Parent>`. Use it as the default value of the parent drop-down
filter (`defaultValue: $<Parent>/<Name>`). The list then opens filtered on
that parent, and the user can still clear the filter.

> **Example:** `SubCategory_BOF_Overview($Category)` is opened by the
> "Subcategories" button on `Category_BOF_NewEdit`.

## Opening a detail page

| From | DetailViewMode | Title override |
| --- | --- | --- |
| Overview row click | `ViewMode` | `{1}` = `$currentObject/<Name>` |
| Overview New button (create object) | `NewMode` | none |
| Edit button on the detail page | `EditMode` | `{1}` = `$<Entity>/<Name>` |
