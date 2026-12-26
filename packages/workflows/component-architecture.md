# Assign data ownership before building a component

**Mandatory project policy for agents.** Apply it to new components and new entities, relationships and editors in existing components, regardless of whether the authoring route is the JCB interface, an imported Package or MCP. JCB supports other designs. A supported feature, a working example or an imported record does not grant an exception.

## Plan the data first

1. List the durable records the component owns. Include detail, junction, queue, history, managed-file and internal tables. For each, identify the attached **standard Admin View**, its Fields, its own application `guid`, how users reach its generated editor or which operation manages it, and who can create, read, change and delete records. A hidden menu does not remove the need for the view. Component Options and session-only state do not need invented tables.
2. Map each stored relationship from its source column to the target **row** GUID. Include scope, optionality, lookup index, delete behaviour and how the target is chosen. Keep Joomla's local numeric `id`. Follow [application identities](application-identities.md) for unique non-null identities, both native GUID hooks on editable views, copy/import behaviour and external keys. Apply this even to small, single-site components.
3. Separate what people need to **see**, **decide** and **change**. For each change, name the records, permitted fields, validation, expected result and failure behaviour. A request for one screen may span several owners. One Admin View can also satisfy many requirements.
4. [Compose the standard Admin View first](#compose-the-standard-admin-view-first). For each proposed Custom Admin View, record the remaining task and why it belongs there. Trace buttons, JavaScript, AJAX, controller/model methods and delegated Powers to the actual writes. Keep this short map with the design and update it when the implementation changes. An empty write list means read-only.

## Place work at the trigger that needs it

Before creating a handler, name the existing feature or public building blocks you will reuse, the single owner of the operation, the trigger and what still runs when the feature is not used. Keep this in the ordinary design notes; it is not a separate approval, workflow or artifact. If you add code, state the specific behaviour that configuration or an existing capability cannot supply. Use the smallest combination that meets the requirement. Apply the [single implementation and maintenance rule](../../standards/authored-code.md#one-responsibility-one-implementation-one-point-of-maintenance) to each shared operation: its callers reuse the native feature or existing helper/service, while genuinely new shared behaviour belongs in one maintained component-owned implementation.

| Work | Native owner and trigger |
| --- | --- |
| Site-specific choices | Component Global Configuration (installed Component Options) for component defaults, or plugin options for plugin-owned settings. Read the option in the owning operation. Preserve existing choices on upgrade. |
| Release-time setup or existing-data conversion | The appropriate [Dash & Install lifecycle](extension-upgrade.md#call-a-migration-power-from-the-installer); a short install/update call invokes a Power. An upgrade is not a frontend request, a custom migration screen or a second ordinary save path. |
| Behaviour shared at a real Joomla event | Reuse an existing compatible plugin where available. Use a JCB plugin for new event-owned work, with the correct client, event and narrow context. Exit before costly work outside the intended context. A plugin that runs globally is not automatically cheaper than a component-local call. |
| Content decoration or embedded output | [JCB's generated content preparation and display events](dynamic-get.md#prepare-frontend-content-with-joomla-plugins); select the field only where the prepared result is needed. |
| Conditional lookup after an interaction | The owning view's native AJAX task delegates to its normal service, with server-side permissions and input validation. Run it for the interaction that needs it, not as a second copy of every page's data load. |
| Component-specific reads, writes and reusable business rules | Use Dynamic Get or the owning model for data, native saves for ordinary edits, and one cohesive Power for genuinely shared behaviour. Keep presentation focused on the result. |

Verify the intended invocation and an ordinary path where it must not run. For example, a detail view selects and prepares the body; the list selects only the fields it renders. Fix unnecessary selections, duplicate handlers or work in the wrong lifecycle first. Add caching, background jobs or a separate service only when the requirement actually calls for them.

## Compose the standard Admin View first

**Complexity alone never justifies a Custom Admin View.** Before choosing a screen, translate the request into operations and work out how the relevant features below fit together. Search for [reusable implementations](../../standards/entity-reuse.md) and inspect their actual settings, dependencies and callers. Start from the [owning view](../models/admin-views.md), including its generated list, editor and save lifecycle.

| Responsibility | Native options to investigate | Check before adding code |
| --- | --- | --- |
| Organise a large editor | Fields, tab assignments, [custom tabs](../models/admin-views.md#tabs-linked-views-and-actions), layouts and [conditions](../models/admin-views.md#conditions-are-form-behaviour) | Distinguish presentation, permissions and what happens to hidden values on save. |
| Select or edit a related record | [Modal selection](modal-relationships.md) with edit, new and [return](return-to-origin.md) where required | Confirm the selector stores the target row GUID and preserves the parent’s work. |
| Work with children | [Linked lists](../models/admin-views.md#tabs-linked-views-and-actions) for independent edits, [normalised subforms](normalized-subforms.md) for inline collections | Check ownership, omitted children, delete semantics, copy and failure recovery. A filtered subset must not replace the full collection. |
| Search, filter and combine list data | Field list/filter settings, [column relations](../models/admin-views.md#relations-are-list-composition) and list query hooks | Column formatting does not establish a stored relationship. Check filters, joins and access together. |
| Enforce rules | [Field validation](field-validation.md) for a Field constraint, the appropriate model hook or shared Power for rules spanning records | Identify the server check used by every writer. A client preview cannot enforce it. |
| Add an operation | [Single or list toolbar action](admin-authoring-patterns.md#3-a-native-administrator-action-with-controller-and-model) with its controller task and model operation | Verify selection, unsaved input, token, authorisation and return behaviour. A new task often needs no new screen. |
| Give immediate feedback or tailor presentation | A Field, layout or custom tab with [view scripts](../models/admin-views.md#place-php-and-scripts-in-their-actual-contexts) and an AJAX lookup if needed | Try embedding the interaction in its owner. Keep ordinary Save intact. Check the [supported override target](../../super-powers/workflows/replace-administrator-class.md#choose-the-native-owner-first) before replacing a class. |

Combine these features into the **smallest working design**. For a doubtful capability, inspect the target editor, matching example or compiler path. If the outcome still depends on an uncertain interaction, compile a focused example and exercise it. Record what you checked and what happened. There is no need to build two full implementations. See [one editor, three requirements](admin-authoring-patterns.md#one-editor-three-requirements).

Implementation speed, personal familiarity and the absence of a ready-made example do not establish a JCB limitation. If a test fails, check configuration, wiring and the generated result. [Trace the owning source](debug.md#trace-a-gui-code-field) before redesigning the screen. Mark an unresolved capability **Unverified** and continue independent work.

### Decide what still needs a separate screen

1. **Ordinary maintenance.** If the generated list, edit form and actions can satisfy the requirement together, use them. Keep this choice even for a large payload, many children, live previews or a request labelled “designer”.
2. **Presentation and coordination.** A Custom Admin View can combine existing records for a distinct overview or workflow, open the owning editors and offer contextual actions. Identify the context and the exact effect of each action.
3. **Specialised interaction.** A JCB-authored Custom Admin View can own the specific interaction that remains when the standard composition cannot meet a concrete requirement without replacing or bypassing its normal lifecycle. Test the strongest plausible alternative, including an embedded control or a list action. Name the required behaviour, the alternative considered, the evidence for the gap and the smallest operation that closes it. Keep unrelated work in the existing views.

All three are native choices within policy. A justified specialist workflow needs no separate owner approval. Review each action independently. Ask whether removing the special interaction would leave a second ordinary editor. If so, move that work back to its owner. Revisit the choice when requirements change.

## Decide who saves

**Ordinary record maintenance belongs to the standard Admin View.** Use the generated forms and save lifecycle for routine creates, edits and child maintenance. A custom workspace can open those editors and [return to the originating view](return-to-origin.md). Preserve state, permissions, validation, history and identity. Never disable an ordinary editor to replace it with a custom form, generic payload or a Power that writes the same records independently.

**Bound each custom write by its purpose.** Use [Dynamic Gets](dynamic-get.md), Templates and Layouts for presentation. A reply may create a single row. A specialised operation may legitimately create, update and remove many related rows together. A large write warrants closer review of the standard options. Define the allowed inputs, targets, writer and failure behaviour. Share the applicable business rules with other entry points. Enforce permissions, parent and tenant scope, allowed fields and identity on the server for every affected row. Reject unrelated changes. Verify recovery and [replacement semantics](normalized-subforms.md#understand-replacement-and-failure-behavior) where applicable.

| User task | Allowed custom responsibility | Standard owner and boundary |
| --- | --- | --- |
| Review tickets and respond | Show queue, history and conversation. Reply accepts the selected ticket, message and permitted attachments. | Ticket and Message have their own views. The reply operation derives the author and links the new message to the authorised ticket GUID. Edit ticket details through Ticket. |
| Upload a file | Invoke the [managed upload](media-files.md) against a known owner. | File and File Type remain attached. Let the uploader manage File rows. Keep manual creation restricted when required. |
| Link a task to a ticket | Select existing records, check scope and apply the link. | Task owns its editable data. Persist the ticket GUID. A separate junction table has its own view, GUID and two typed links. |
| Preview a saved query | Show results and open the relevant editor. | Edit the saved query through its Admin View. A preview grants no right to change the definition. |
| Arrange an exhibition floor | When the [specialised interaction test](#decide-what-still-needs-a-separate-screen) is met, let planners stage and apply one coordinated placement change. | Booth details and exhibitor maintenance stay in their editors. The placement operation validates the whole proposed arrangement. |
| Import a spreadsheet | Coordinate the [documented importer](imports.md) for upload, mapping, preview and progress. | The import operation owns the batch and enforces the same entity rules. A mapping screen confers no general record-editing permission. |

System-managed and audit rows may deliberately have read-only views. Record their creation and retention path. Never enable unrestricted manual saves to satisfy a check. Keep [menu visibility](../models/component.md#choose-dashboard-shortcuts-by-work-frequency) separate from authorisation.

## Exceptions and existing data

Only an explicit project-owner decision can authorise a departure, such as bypassing the owning editor for ordinary maintenance. Record the decision, affected tables, links or actions, why native options were insufficient, and the alternative integrity and acceptance checks. Reuse an existing decision within its stated scope. A request for a dashboard, designer, faster entry or a custom appearance alone grants no exception.

When extending an existing numeric schema, preserve its data and existing consumers. Identify the exact legacy boundary and propose a [reviewed migration](guid-migration.md). Do not silently convert records, invent a second identity or copy the legacy convention into new links. If the target lacks a stable row key, resolve that dependency before implementing the affected relationship. Continue independent work.

## Demonstrate compliance

For a resolved new component export, run the [component architecture check](../../tools/README.md#check-a-new-components-architecture) with your relationship map. Review every reported custom or read-only view. For other projections use the same checks directly on the saved graph. Always complete the evidence checks below.

| Stage | Evidence to collect |
| --- | --- |
| Design | For each proposed custom screen, show the task, the standard composition considered, the remaining need and the permitted writes. For a specialist workflow, show why the best standard option falls short. An unsupported assertion of complexity leaves the choice unverified. |
| Saved source | Reopen the view attachments, Field storage and enabled hooks. Walk each selection, join, subform, import and custom action through its writer. Check custom SQL and hidden writes. An index of view names cannot establish ownership. |
| Compiled output | Compare the plan to the generated tables, indexes, model hooks, forms, controllers and effective SQL, including later ALTER statements. Check for undeclared tables and alternate editors. |
| Installed consumer | Test an ordinary authorised editor and a restricted role. Save and reopen. Inspect actual row keys, unique indexes and stored parent values. Test an edit, a copy, wrong-parent inputs and denied writes. Ensure a rejected action leaves all affected rows unchanged. Verify each custom action changes only its declared data. |
| Portability | Move a parent and its children to a second database whose local IDs differ. Check the same logical links by GUID. Use the [identity test matrix](application-identities.md#verify-the-whole-path) for the enabled paths. |

For example, create two tickets with different GUIDs. Attach a task to the second ticket. Reopen it through the regular editor and inspect the stored link. A GUID in the URL followed by a lookup and storage of the ticket’s numeric ID fails. Conversely, a local numeric ID used by Joomla to route an edit is legitimate when the persisted link is the ticket GUID. Inspect actual types and values even when the column name ends in `_id`.

Report **Pass**, **Fail**, **Unverified** or **Approved exception** for each applicable rule with the evidence, including any owner decision. Treat existing out-of-scope legacy behaviour separately. Correct violations in the maintained source, regenerate and repeat the affected checks. A failure blocks a compliance claim. Missing evidence stays unverified. An exception does not count as a pass. See the [completion receipt](../../workflows/delivery.md#completion-receipt).
