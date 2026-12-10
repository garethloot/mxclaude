# Mendix conventions

<!-- Fill in your own house style. These are placeholders to edit. -->

## Naming

* Entities: PascalCase, singular (`Customer`, not `Customers`).
* Microflows: `ACT_` for actions from pages, `SUB_` for sub-microflows,
  `VAL_` for validation, `DS_` for data sources, `SE_` for scheduled events.
* Pages: `<Entity>_Overview`, `<Entity>_NewEdit`, `<Entity>_View`.

## Structure

* One module per business area. Keep marketplace modules unmodified.
* Put reusable logic in sub-microflows rather than copying activities.

## Security

* Every new entity gets explicit access rules for each module role.
* No page or microflow is reachable by the Anonymous role unless the user
  asks for it.
