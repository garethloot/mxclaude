# Back-office checklist

Part of the `mxc-backoffice` skill, from the central mxclaude repo
(`plugins/mxbackoffice/`). Edit it there.

Work through this before you report a back office as done.

First check that the entity has one validation route: a `BCO_<Entity>` and
default buttons (route A), or `ACT_` flows that call `VAL_<Entity>` and no
BCO_ (route B). Never both.

1. Run `check-errors` on the module through `lisp_run_script`. It must
   report no problems.
2. Run `mxcli lint -p <App>.mpr`:
   * There must be no new BOF001, GBS, SEC or CONV026 findings.
   * Expected findings for this setup:
     * CONV016 ("no event handlers"), on route A only, because the BCO_
       validates on purpose. On route B it must not fire for this entity:
       there is no BCO_.
     * MPR010 ("not inside a layout grid") on the `_BOF_NewEdit` pages,
       because the layout provides the grid.

     Report these as expected. Don't fix them, and don't turn the rules off
     unless the user asks.
3. In the running app, as the back-office role:
   * Clicking a row opens **that** object in the overlay, read-only. The
     title is its name, and Edit and Delete are shown.
   * Edit makes the form editable and shows Save. The title is still the
     name.
   * New opens an empty, editable form with Save and without Delete. The
     title is the entity name.
   * Saving invalid data shows the field messages. The overlay stays open,
     and nothing is saved.
   * A duplicate or empty name shows the entity's message.
   * Saving valid data closes the overlay, and the row appears in the grid.
     On route B, the ACT_'s extra work (related objects, status, and so on)
     is done too.
   * Delete deletes the object and closes the overlay.
   * Each related-entity link shows only in View mode. It opens the related
     overview filtered on this object.
4. As another role: the menu item isn't shown, and the pages can't be
   opened.

If you can't run the app yourself, give the user steps 3 and 4 as a test list.
