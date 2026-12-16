# Validation flows (VAL_)

This rule comes from the central mxclaude repo. Edit it there, not in the
project.

Every `VAL_<Entity>($<Entity>) : Boolean` flow, in `<Entity>/Flows/VAL`, has
the same shape:

* The first action is `declare $IsValid Boolean = true`.
* There is one decision per rule. The caption is a question ("Email filled
  in?"), and the condition is the **valid** case.
  * true goes right, along the main line.
  * false goes down: `set $IsValid = false`, then validation feedback on the
    attribute the message is about. It then flows back into a merge on the
    main line.
* Every check runs, even after one has failed, so the user sees all
  messages at once. Never return from a branch. There is one
  `return $IsValid` at the end.
* Required and unique checks stay on the entity, as validation rules with a
  message. The VAL_ flow holds only rules the entity can't express.
* One caller per entity, never both:
  * By default, a `BCO_<Entity>` before-commit event calls it and returns
    its result, and the pages use the default save button.
  * When the entity's saves go through `ACT_` flows, because a default
    button can't do the job, each such ACT_ calls it first and commits only
    when `$IsValid` is true. The entity then has no BCO_.
* No grant is needed.

Before you build one, open an existing VAL_ flow in the project, if there is
one, and copy its layout. The MDL template with layout coordinates is
`{{PLUGIN_ROOT}}/snippets/val.mdl`. The before-commit event is in
`{{PLUGIN_ROOT}}/snippets/bco.mdl`.
