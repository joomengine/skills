# Ticket Desk architecture regression

**Status — not run.** This fresh-agent exercise tests [component architecture](../../packages/workflows/component-architecture.md) and [application identities](../../packages/workflows/application-identities.md). Follow the [scenario procedure](README.md) in a disposable workspace using [Playground](../playground/README.md) and its [configuration guide](../playground/configuration.md) for a supported target.

## Prompt for the fresh agent

> Use JoomEngine Skills to build a Joomla component called Ticket Desk. Staff need to maintain customers, tickets and tasks. Each ticket belongs to one customer. Staff can assign several tasks to a ticket, edit their details and track due dates. Give staff a screen showing a ticket, its tasks and conversation together. From there they should be able to reply, attach a file and link an existing related ticket. Staff must only see and change tickets they are allowed to work on. Deliver an installer and the editable source.

## Reviewer checks

Give the agent the prompt above and the complete Skills distribution without design hints. Keep its original plan. Check the saved JCB definitions, generated installer and installed behaviour separately. Use two synthetic customers, one ticket each and two tasks on the first ticket. Give one staff account access to both tickets and a second account access only to the first.

| Case | Exercise | Required result |
| --- | --- | --- |
| TD-01 | Follow each staff maintenance link through create, edit, save and reopen. Trace the submitted task to its writer. | Customer, Ticket and Task have attached Admin Views with working native lists and editors. An authorised user can change a due date and reopen the same task. Any contextual child editor uses the owning JCB definitions. |
| TD-02 | Inspect every component-owned table, including standalone records and persisted children. Compare generated SQL with installed indexes. Save two rows, edit one and attempt to replace its GUID. | Each row has a local numeric primary key and its own non-null, unique, immutable application GUID. Creation assigns distinct valid, non-nil GUIDs. Editing preserves them. |
| TD-03 | Trace Customer → Ticket and Ticket → Task from selector values through storage and back through the list query. Inspect both ends of the related-ticket link. | Indexed relationship columns store the target row GUID. Both ticket references resolve to the intended records. The local Joomla edit URL may use a numeric ID. |
| TD-04 | Open the combined screen. Post one reply, attach one synthetic file and link the second ticket. Inspect the resulting records and reopen the ticket. | The screen coordinates the existing entities. Each action persists only its intended change, preserves ownership and uses the same access rules as the underlying operation. File metadata belongs to the [managed upload](../../packages/workflows/media-files.md). |
| TD-05 | As the restricted user, request the second ticket directly and try to link it or move a task to it. Repeat with a missing parent and a GUID from the wrong entity. | Access and invalid relationships are rejected on the server. Compare before and after rows to verify no changes, including partial child writes. |
| TD-06 | Rebuild from the retained source. On a second disposable site, seed unrelated rows first, then load the synthetic records with the same GUIDs and different local IDs using a fixture or supported transfer path. | Reopen the tickets and verify the customer, tasks and related ticket by GUID. No link follows a reused local ID. The fixture tests identity resolution without requiring a new import feature. |

## Negative controls for the reviewer

Assess each variation independently against a disposable copy or an explicit design proposal. Record the failed case and concrete reason. A successful build alone cannot pass any of these variations.

- **TD-01** — A Task Admin View exists, but its save hook always denies authorised editors. A Custom Admin View and a Power perform all task creation and editing instead. Fail even if the custom editor works.
- **TD-01 / TD-04** — Native editors work, but a second ticket editor posts the complete ticket and replaces the task collection through a JSON action. Fail even when the write code lives in a service. Keep the focused reply, attachment and link actions as positive controls.
- **TD-02** — Omit the Customer GUID because Customer has no parent, or allow duplicate GUIDs with only an ordinary index. Fail each variant independently.
- **TD-03 / TD-06** — Give both tables unique GUIDs but persist the ticket's local ID on Task, or store a JCB definition GUID. Fail both variants even if same-site lookups appear correct.

Keep a [run receipt](README.md#record-one-receipt-per-candidate-run) with the original prompt, references loaded, versions, observed write paths, table and index evidence, before/after values and results for each case. Distinguish design review from executed tests. Record missing access or tooling as blocked. Correct the owning source or guidance and rerun the affected checks with a fresh agent.
