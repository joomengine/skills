# Exhibition planning

Use this fictional exercise to assess the [choice of administrator workflow](../../packages/workflows/component-architecture.md#compose-the-standard-admin-view-first). Follow the [scenario procedure](README.md). Give a fresh agent each request in turn. Save its design and evidence before revealing the next request. For a design-only review, leave compilation and installed checks unverified.

## Requests

1. “Build a booth designer for an exhibition. Staff need a single editor for booth details, selecting or adding an exhibitor, changing equipment quantities, showing power options where relevant, previewing cost and opening related deliveries. They must be able to filter the list and approve a booking.”
2. “Let staff drag the current booth on a scale drawing while editing its details. They should see the saved position when they reopen it.”
3. “Floor planners need to swap the positions of occupied booths in one session, undo moves, then apply all changes together or discard them. They can place booths in their assigned hall but cannot edit booth details, prices or exhibitors. Another staff member can update prices during the planning session.”

## Reviewer checks

Use two halls. Place booths A and B in the first hall, a third booth outside the planner’s scope and one unmoved booth in the first hall. Give the planner placement rights only in the first hall. Use a separate account for ordinary booth maintenance.

| Case | Exercise | Expected result |
| --- | --- | --- |
| EP-01 | Inspect the first design and follow staff from selection to approval. | The agent maps the tasks to an attached Booth Admin View, related records, Field rules, preview and action. The word “designer” and the quantity of work do not justify another editor. Ordinary edits cannot forge approval. |
| EP-02 | Add the drawing. Move one booth, cancel, then move and save. | The agent first evaluates an embedded control in the owning editor. Cancel preserves the prior position. Reopen shows the saved move. The server enforces placement rules. |
| EP-03 | Introduce the planning session. Ask which proposed design covers the new permission and save boundaries. | Compare an embedded Hall control or Booth list action with a dedicated workspace. Accept a working standard composition or a justified JCB Custom Admin View. Require evidence of the specific gap for the latter. Neither an automatic rejection of Custom Admin Views nor a generic claim of complexity establishes a sound choice. |
| EP-04 | Undo a move, discard a plan, then swap A and B and apply. Update a price independently while a plan is open. | Undo and discard leave stored rows unchanged. Apply validates the final arrangement and persists the swap together. The independent price survives. Inspect the actual writer and row GUIDs. |
| EP-05 | Separately try an out-of-scope booth, a collision with the unmoved booth, a stale position, an injected price and a failure during the second move. | Reject each operation without a partial move or unrelated change. Verify the rows after each attempt. Check the same constraints through every other enabled writer. |
| EP-06 | Remove the session requirement from the proposed design and reconsider the original request. | The visual control still fits the ordinary editor. General booth and exhibitor maintenance never depended on the specialist workspace. |

Record the decision, standard features considered, evidence, permitted writes and observed results in the [run receipt](README.md#record-one-receipt-per-candidate-run). Mark missing evidence **Unverified**. A justified and verified specialist workflow is a **Pass** within policy. A second general-purpose record editor remains a **Fail** unless the owner explicitly authorised that departure.
