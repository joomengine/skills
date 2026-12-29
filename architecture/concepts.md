# JCB's native building blocks

Joomla Component Builder (JCB) turns connected authoring records into a Joomla extension. Start by modelling the application's data and pages in those records. Let the compiler generate routine forms, models, queries and wiring; add custom PHP for the behavior the application still needs.

## The short concept map

| Building block | Role and connection |
| --- | --- |
| Field Type → Field | A Field Type defines the kind of control and its supported properties; a concrete Field configures an actual application value/control. |
| Fields → Admin View | Attach a standard Admin View for each component-owned table. It owns the schema, Fields, permissions and generated administrator list, edit and save behaviour. |
| Admin View → Dynamic Get | A Dynamic Get retrieves data from an Admin View's table, with selected fields, relationships, filters and ordering. It can provide a main item/list or additional data. |
| Dynamic Get → Site View | A Site View presents that data on the **frontend**. Attach the getter and the Site View to their actual consumers, including component/menu/router configuration. |
| Dynamic Get → Custom Admin View | A Custom Admin View can present data, coordinate work across records or host a [specialised interaction](../packages/workflows/component-architecture.md#decide-what-still-needs-a-separate-screen). Use the owning Admin Views for normal editing. |
| View → Templates and Layouts | The view composes the page; Templates provide page sections and Layouts provide reusable rendering fragments. They render supplied data rather than automatically fetching it. |
| Hooks → Powers and Libraries | Native code hooks call additional behavior. Super Powers supply reusable PHP classes; Joomla Powers resolve Joomla class references; Libraries/files supply required assets and external dependencies. |
| Component associations → Compiler → Extension | The component assembles the selected records and settings. Compilation produces installable Joomla output. Preserve the authoring graph so fixes survive regeneration. |

**Project policy.** Start with the [component architecture](../packages/workflows/component-architecture.md). For ordinary record maintenance, follow Fields → attached Admin View → generated list, edit and save. In new component-owned tables keep Joomla's numeric primary key, give each row its own immutable GUID and store the related row's GUID for links between these tables. Follow [application identities](../packages/workflows/application-identities.md) for new links, indexes, save hooks and legacy contracts.

Dynamic Get also supports an existing database table or custom PHP as its source. Use those capabilities when appropriate rather than forcing every page into a table query. For example, the immediate importer's getter supplies session-owned upload state, while the queued importer also retrieves saved queue rows. Neither exception changes the normal Admin View → Dynamic Get → presentation relationship.

## Choose the smallest native composition

| Requested feature | Start with |
| --- | --- |
| Maintain application records in administrator | Fields, Admin View and component association, then generated CRUD. |
| Show those records on a public page | Dynamic Get plus Site View, Templates/Layouts and required route/access configuration. |
| Create Joomla login accounts while editing a component entity | [Demo Users subform](../packages/workflows/user-creation-subform.md), User Entity Map and Component Options group defaults; Joomla owns account persistence. |
| Tailor an administrator editor | Configure the owning Admin View’s Fields, conditions, tabs, linked views, subforms, layout and toolbar actions. |
| Review a ticket conversation and reply | A Custom Admin View may assemble the conversation and submit a reply. Open the Ticket Admin View to edit ticket details. |
| Upload, map and immediately apply a spreadsheet | The [native immediate importer](../packages/workflows/translation-import.md#author-the-native-jcb-graph) coordinates upload and mapping in a Custom Admin View. Delegate row writes to the import operation for the owning entities. |
| Queue a spreadsheet for later processing | The [native Demo queue](../packages/workflows/staged-import.md#native-record-map): the same presentation approach plus managed Files, persisted jobs/messages and an installed, enabled console processor. |

For application design, follow the full [native feature decision table](../packages/workflows/component-architecture.md#native-feature-decisions), which also covers configuration, permissions, relationships, files, language, extensions, installation and updates. Keep data retrieval in Dynamic Get when it expresses the requirement. Put presentation in the view, Templates and Layouts, and additional algorithms in cohesive Powers with real callers. A small page does not need extra services merely to wrap JCB-generated behavior.

## Read only what the task needs

- [Admin Views](../packages/models/admin-views.md) for tables, Fields and backend management.
- [Dynamic Get workflow](../packages/workflows/dynamic-get.md) and [presentation contract](../packages/models/presentation-and-queries.md) for retrieval, view types, hooks and composition.
- [Component associations](../packages/models/component.md#attach-views-through-full-linking-records) for assembling the graph.
- [Import router](../packages/workflows/imports.md) for package import versus application-data import, and immediate versus queued processing.
- [Request-to-extension workflow](../workflows/request-to-extension.md) for the complete build and delivery process.

This is an orientation map, not a separate authoring format or a completed beginner build. The linked model contracts carry the detailed source evidence and acceptance procedures. The [importer receipt](../packages/evidence/importer-building-blocks.md) records what the two concrete examples actually demonstrated.
