# Mendix conventions

These conventions override the naming used in mxcli's documentation, its
skills and its examples, and in Studio Pro's built-in skills. Those use other
prefixes (`SUB_`, `DS_`, `SE_`, `SCH_`, `ENUM_`, `JA_`, `JSON_`, `EMM_`, ...)
and other folder layouts: don't copy them. Our `GBS###` lint rules check
these conventions, and the snippets in the mendix-workflow rule show them in
working MDL.

## Naming

We follow the Mendix naming conventions, with our own changes below:
https://docs.mendix.com/refguide/naming-convention-best-practices/

* Modules: UpperCamelCase, named for what the module does
  (`CustomerManagement`). No prefix.
* Entities: singular PascalCase, no abbreviations or underscores
  (`Customer`, not `Customers`).
* Attributes: PascalCase, no abbreviations or underscores (`FirstName`).
  Purely technical attributes start with `_`.
* Associations: keep the generated name. When two entities have more than
  one association, add the purpose (`Person_Address_Delivery`).

### Microflow prefixes

Pattern: `{PREFIX}_{Entity}_{Operation}`, e.g. `ACT_Vendor_StartWorkflow`.
A microflow that fits none of these gets no prefix.

| Prefix | Use |
| --- | --- |
| `ACT_` | Action from a button, menu or navigation item |
| `DSS_` | Data source that returns a single object (data view) |
| `DSL_` | Data source that returns a list (list view, data grid) |
| `VAL_` | Validation; returns a Boolean named `IsValid` (`returns Boolean as $IsValid`) |
| `OEN_` / `OCH_` / `OLE_` | On enter / on change / on leave of an input widget |
| `CAL_{Entity}_{Attribute}` | Calculated attribute |
| `BCO_` / `ACO_` | Before / after commit event of `{Entity}` |
| `BCR_` / `ACR_` | Before / after create event |
| `BDE_` / `ADE_` | Before / after delete event |
| `BRO_` / `ARO_` | Before / after rollback event |
| `SCE_` | Scheduled event; give the event the same name as its microflow |
| `TEST_` or `UT_` | Unit test |
| `WFA_` | Workflow user assignment |
| `WFS_` | Workflow system action |
| `WFC_` | Workflow user task "on created" event |
| `CWS_` / `CRS_` | Consumed web service / REST operation |
| `PWS_` / `PRS_` / `POS_` | Published web service / REST / OData operation |
| `DCM_` | Dynamic Case Management task |
| `ASU_` / `BSD_` / `HCH_` | Sub-microflow of `AfterStartUp` / `BeforeShutDown` / `HealthCheck` |

The app-level microflows themselves are named `AfterStartUp`, `BeforeShutDown`
and `HealthCheck`, without a prefix. They and their sub-microflows sit in a
`Flows/App/` folder, at module level or under the entity they belong to.

### Other documents

| Name | Document |
| --- | --- |
| `SNI_` | Snippet |
| `ENU_` | Enumeration, named for the business meaning (`ENU_ShippingStatus`) |
| `Responsive_` / `Tablet_` / `Phone_` / `NativePhone_` / `Popup_` / `Atlas_` | Layout |
| `IMM_` / `EXM_` | Import / export mapping |
| `XSD_` | XML schema |
| `JSN_` | JSON structure |
| `JAA_` | Java action |
| `JSA_` | JavaScript action |
| `DLM_` | Deep link microflows |

Workflows have no prefix: name them after the context entity, as a noun plus
verb (`EmployeeOnboarding`).

### Page suffixes

A page in an entity folder starts with `<Entity>_`. The suffixes below are
recommended, not required: use one when it fits, otherwise name the page
after what it does.

| Suffix | Page |
| --- | --- |
| `_Overview` | List of one entity |
| `_New` / `_Edit` / `_NewEdit` | Create / edit / create or edit an object |
| `_View` | Read-only view of an object |
| `_Select` / `_MultiSelect` | Pick one / several objects |
| `_Tooltip` | Tooltip |
| `_Workflow` | Handle one workflow user task |

Home pages: `Home_Desktop_Default`, `Home_Tablet_Default`, `Home_Phone_Default`,
and `Home_{Desktop|Tablet|Phone}_{UserRole}` for role-specific ones.

## Structure

* One module per business area. Keep marketplace modules unmodified.
* Put reusable logic in sub-microflows rather than copying activities.

### Folders in a module

Every module uses this folder layout. `<Entity>` is a folder named exactly
like an entity in the module's domain model. `_<OtherModule> <Entity>` is an
entity in another module. Everything else is a literal folder name.

```
<Module>
├── _<OtherModule> <Entity>/      an entity from another module (see below); same layout as <Entity>/
├── <Entity>/
│   ├── Flows/                    sub-microflows and sub-nanoflows
│   │   ├── ACT/                  action microflows and nanoflows
│   │   ├── App/                  app-level microflows and their sub-microflows (ASU_, BSD_, HCH_)
│   │   ├── CAL/                  calculated attribute microflows (CAL_)
│   │   ├── DS/                   data source microflows and nanoflows
│   │   ├── Events/               entity event handlers (BCO_, ACO_, BCR_, ACR_, BDE_, ADE_, BRO_, ARO_) and scheduled events (SCE_)
│   │   ├── Integration/          consumed and published service operations (CWS_, CRS_, PWS_, PRS_, POS_)
│   │   ├── UIEvents/             on enter / on change / on leave flows (OEN_, OCH_, OLE_) and deep links (DLM_)
│   │   ├── VAL/                  validation microflows and nanoflows (VAL_)
│   │   ├── Workflow/             workflow and case management microflows (WFA_, WFS_, WFC_, DCM_)
│   │   └── Entity_Microflows/
│   ├── Pages/                    pages and snippets
│   └── Resources/
├── Unit Tests/
│   └── <Entity>/
│       ├── Unit Test Flows/      unit test microflows
│       └── Unit Test Resources/  unit test enumerations
├── Flows/                        sub-microflows and sub-nanoflows not tied to one entity
│   ├── ACT/                      action microflows and nanoflows
│   ├── App/                      AfterStartUp, BeforeShutDown, HealthCheck and their sub-microflows (ASU_, BSD_, HCH_)
│   ├── DS/                       data source microflows and nanoflows
│   ├── Events/                   scheduled events (SCE_)
│   ├── Integration/              consumed and published service operations (CWS_, CRS_, PWS_, PRS_, POS_)
│   ├── UIEvents/                 on enter / on change / on leave flows (OEN_, OCH_, OLE_) and deep links (DLM_)
│   ├── VAL/                      validation microflows and nanoflows (VAL_)
│   └── Workflow/                 workflow and case management microflows (WFA_, WFS_, WFC_, DCM_)
├── Pages/                        pages and snippets not tied to one entity
└── Resources/                    enumerations and constants
```

* The subfolders of `Flows/` are only required when that `Flows/` folder has
  more than 10 flows, subfolders included. With 10 or fewer, flows may sit
  directly in `Flows/`. A flow that is in a subfolder must be in the right one.
* Sub-flows (except `ASU_`, `BSD_` and `HCH_`) have no prefix and no folder
  of their own: they sit directly in a `Flows/` folder, next to `ACT/` and
  `DS/`.

* A document that belongs to one entity goes under that entity's folder.
  Only what is shared by several entities goes in the module-level `Flows/`,
  `Pages/` and `Resources/`.

### Entities from other modules

When a module has pages or flows for an entity that lives in another module,
they go in a top-level folder named `_<OtherModule> <Entity>`: an
underscore, the other module's name, a space, and the entity's name
(`_Administration Account`). The underscore puts these folders together, at
the top, apart from the module's own entities.

* Inside it, use the same folders as an entity folder: `Flows/` with `ACT/`,
  `App/`, `CAL/`, `DS/`, `Integration/`, `UIEvents/`, `VAL/`, `Workflow/`,
  and `Pages/`, `Resources/`.
* Name documents as for an own entity, after the entity alone, without the
  module: `ACT_Account_Deactivate`, `Account_Overview`.
* Unit tests for it go in `Unit Tests/_<OtherModule> <Entity>/`.
* Event handlers (`BCO_`, `ACO_`, ...) of the other module's entity belong to
  that module, not here: an entity's events live in its own module.
* Use this folder only when the documents belong to this module's feature.
  If they only make sense with the other module, put them in that module.

```
Sales
├── Customer/
└── _Administration Account/
    ├── Flows/
    │   └── ACT/                  ACT_Account_LinkCustomer
    └── Pages/                    Account_Select
```

## Security

* Every new entity gets explicit access rules for each module role.
* Every flow the UI calls (`ACT_`, `DSS_`, `DSL_`, `OEN_`, `OCH_`, `OLE_`)
  has at least one allowed role.
* No page or microflow is reachable by the Anonymous role unless the user
  asks for it.
