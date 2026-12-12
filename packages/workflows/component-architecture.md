# Assign data ownership before building a component

**Mandatory project policy for agents.** Apply it to new components and new entities, relationships and editors in existing components, regardless of whether the authoring route is the JCB interface, an imported Package or MCP. JCB supports other designs. A supported feature, a working example or an imported record does not grant an exception.

## Plan the data first

1. List the durable records the component owns. Include detail, junction, queue, history, managed-file and internal tables. For each, identify the attached **standard Admin View**, its Fields, its own application `guid`, how users reach its generated editor or which operation manages it, and who can create, read, change and delete records. A hidden menu does not remove the need for the view. Component Options and session-only state do not need invented tables.
2. Map each stored relationship from its source column to the target **row** GUID. Include scope, optionality, lookup index, delete behaviour and how the target is chosen. Keep Joomla's local numeric `id`. Follow [application identities](application-identities.md) for unique non-null identities, both native GUID hooks on editable views, copy/import behaviour and external keys. Apply this even to small, single-site components.
3. Start each maintenance workflow in the [standard list and edit views](../models/admin-views.md). Use Fields, validation rules, conditions, tabs, linked lists, [modal selection](modal-relationships.md), [normalised subforms](normalized-subforms.md), [toolbar actions](admin-authoring-patterns.md) and layouts as needed. For a visual change, check [administrator overrides](../../super-powers/workflows/replace-administrator-class.md) before designing another save path.
4. For each proposed Custom Admin View, state the display or coordination need that remains. List every action, context, allowed input, authorisation check, target record and writer. Trace buttons, JavaScript, AJAX, controller/model methods and delegated Powers to the actual writes. Keep this short map with the design and update it when the implementation changes. An empty write list means read-only.

## Decide who saves

**Ordinary record maintenance belongs to the standard Admin View.** If users supply the attributes of a business record, maintain a list, edit an aggregate or synchronise child collections, use its generated forms and save lifecycle. A custom workspace can open those editors and [return to the originating view](return-to-origin.md). Preserve state, permissions, validation, history and identity. Never disable an ordinary editor to replace it with a custom form, generic payload or a Power that writes the same records independently.

**A Custom Admin View may present or coordinate existing data.** Use [Dynamic Gets](dynamic-get.md), Templates and Layouts for presentation. A narrowly scoped write is appropriate when it supports one named action in an existing context, takes only that action’s inputs and delegates to the authorised operation. Keep its business rules shared with other entry points. Verify the parent, tenant where applicable, permissions and permitted fields on the server. A small field count, one Save button or moving writes into a service does not make a full editor incidental.

| User task | Allowed custom responsibility | Standard owner and boundary |
| --- | --- | --- |
| Review tickets and respond | Show queue, history and conversation. Reply accepts the selected ticket, message and permitted attachments. | Ticket and Message have their own views. The reply operation derives the author and links the new message to the authorised ticket GUID. Edit ticket details through Ticket. |
| Upload a file | Invoke the [managed upload](media-files.md) against a known owner. | File and File Type remain attached. Let the uploader manage File rows. Keep manual creation restricted when required. |
| Link a task to a ticket | Select existing records, check scope and apply the link. | Task owns its editable data. Persist the ticket GUID. A separate junction table has its own view, GUID and two typed links. |
| Preview a form or query | Render the preview, coordinate selection and open the relevant editors. | Maintain form definitions, fields, properties and saved queries in their standard views. A whole-definition save with arbitrary child additions and deletions is a second editor. |
| Import a spreadsheet | Coordinate the [documented importer](imports.md) for upload, mapping, preview and progress. | The import operation owns the batch and enforces the same entity rules. A mapping screen confers no general record-editing permission. |

System-managed and audit rows may deliberately have read-only views. Record their creation and retention path. Never enable unrestricted manual saves to satisfy a check. Keep [menu visibility](../models/component.md#choose-dashboard-shortcuts-by-work-frequency) separate from authorisation.

## Exceptions and existing data

Only an explicit project-owner decision can authorise a departure. Record the decision, affected tables, links or actions, why native options were insufficient, and the alternative integrity and acceptance checks. Reuse an existing decision within its stated scope. Otherwise proceed with the standard design. A request for a dashboard, designer, faster entry or a custom appearance alone grants no exception.

When extending an existing numeric schema, preserve its data and existing consumers. Identify the exact legacy boundary and propose a [reviewed migration](guid-migration.md). Do not silently convert records, invent a second identity or copy the legacy convention into new links. If the target lacks a stable row key, resolve that dependency before implementing the affected relationship. Continue independent work.

## Demonstrate compliance

For a resolved new component export, run the [component architecture check](../../tools/README.md#check-a-new-components-architecture) with your relationship map. Review every reported custom or read-only view. For other projections use the same checks directly on the saved graph. Always complete the evidence checks below.

| Stage | Evidence to collect |
| --- | --- |
| Saved source | Reopen the view attachments, Field storage and enabled hooks. Walk each selection, join, subform, import and custom action through its writer. Check custom SQL and hidden writes. An index of view names cannot establish ownership. |
| Compiled output | Compare the plan to the generated tables, indexes, model hooks, forms, controllers and effective SQL, including later ALTER statements. Check for undeclared tables and alternate editors. |
| Installed consumer | Test an ordinary authorised editor and a restricted role. Save and reopen. Inspect actual row keys, unique indexes and stored parent values. Test an edit, a copy, wrong-parent inputs and denied writes. Ensure a rejected action leaves all affected rows unchanged. Verify each custom action changes only its declared data. |
| Portability | Move a parent and its children to a second database whose local IDs differ. Check the same logical links by GUID. Use the [identity test matrix](application-identities.md#verify-the-whole-path) for the enabled paths. |

For example, create two tickets with different GUIDs. Attach a task to the second ticket. Reopen it through the regular editor and inspect the stored link. A GUID in the URL followed by a lookup and storage of the ticket’s numeric ID fails. Conversely, a local numeric ID used by Joomla to route an edit is legitimate when the persisted link is the ticket GUID. Inspect actual types and values even when the column name ends in `_id`.

Report **Pass**, **Fail**, **Unverified** or **Approved exception** for each applicable rule with the evidence, including any owner decision. Treat existing out-of-scope legacy behaviour separately. Correct violations in the maintained source, regenerate and repeat the affected checks. A failure blocks a compliance claim. Missing evidence stays unverified. An exception does not count as a pass. See the [completion receipt](../../workflows/delivery.md#completion-receipt).
