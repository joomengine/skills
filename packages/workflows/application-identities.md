# Require and preserve application GUIDs

**Project policy.** Apply this requirement to every new component-owned entity and every new relationship between component-owned records, including additions to an existing application. Use it with the [component architecture review](component-architecture.md) before authoring Fields, views, subforms, imports or APIs. The [Package identity contract](../specification.md#typed-identities-and-supported-families) governs blueprint records separately.

## Contents

- [Require row GUIDs and GUID links](#require-row-guids-and-guid-links)
- [Author the Fields](#author-the-fields)
- [Maintain existing numeric links](#maintain-existing-numeric-links)
- [Preserve identity through the save lifecycle](#preserve-identity-through-the-save-lifecycle)
- [Verify the whole path](#verify-the-whole-path)
- [Source and evidence limits](#source-and-evidence-limits)

## Require row GUIDs and GUID links

1. **Every entity must have its own stored `guid`.** Keep Joomla's local numeric primary key `id`. Attach a persisted, immutable, nonempty `guid` Field with `NOT NULL` and a database `UNIQUE` constraint on `guid` alone. This includes independent, child, junction and internal records even when their menus are hidden or they have no current relationships.
2. **Every internal relationship must store the target row's GUID.** Index the reference and match the target type and collation. Each junction row has its own GUID and a GUID reference to each endpoint. A public UUID alongside a numeric parent link fails this rule. Apply the same key to selectors, linked views, joins, subforms, seeds, imports and writes.
3. **Preserve Joomla and external contracts.** Resolve a GUID to the local numeric ID when Joomla needs it for an edit task, route, Table or asset. Keep Joomla-managed user, access, category and other external keys in the format their owner requires. Quantities and business values have separate semantics.

Only the project owner can explicitly authorize a departure for a specific entity, link or write path. Record the decision, affected scope and alternative in the review. A local-only installation, an imported example or technical support for integer links grants no exception. Preserve [existing numeric contracts](#maintain-existing-numeric-links) during unrelated maintenance.

| Layer | Product example | Rule |
| --- | --- | --- |
| Definition | Product Admin View's package GUID | Preserve across blueprint repositories; allocate a new definition identity only for an independent adaptation |
| Application row | Product `guid` | Preserve when moving the same business record between installations |
| Local row | Product `id` | Resolve in the destination; do not assume exported numeric IDs are available or mean the same row |
| Business key | Variant `sku` | Define uniqueness, case and mutability independently; it does not replace every entity's identity |

GUIDs aid data portability; database replication, conflict resolution, ownership and deletion propagation still need an explicit design. Keep typed relationships: a Variant's Product GUID must resolve in the Product table, not whichever table happens to contain that string. Enforce uniqueness per entity table rather than inventing one cross-table database constraint.

## Author the Fields

For a Product with many Variants, create **both Product and Variant Admin Views**, attach them to the component and author these runtime columns through their Fields:

| Table | Column | Contract |
| --- | --- | --- |
| Product | `id` | Retained Joomla numeric primary key |
| Product | `guid` | Immutable application identity, `NOT NULL UNIQUE` |
| Variant | `id`, `guid` | Local primary key and a separate immutable `NOT NULL UNIQUE` row GUID |
| Variant | `product_guid` | Indexed GUID referencing Product `guid`. Many variants can refer to one product. |
| Variant | `sku` | Separately defined business uniqueness |

1. Search existing concrete GUID and relationship Fields before creating variants. Inspect XML, validation, save hooks and dependency closure; a readonly control is presentation, not server enforcement.
2. Use a consistent string representation, such as lowercase hyphenated GUIDs in `VARCHAR(36)`. Set the entity's own `guid` Field to Unique Key (`indexes=1`) and `null_switch=NOT NULL`. Use an ordinary key (`indexes=2`) for the many-to-one `product_guid` reference. Set its nullability according to whether the relationship is required. Verify the resulting columns and indexes in both generated and installed SQL. The compiler's `DatabaseUniqueGuid` registry alone proves no SQL constraint.
3. Validate incoming nonempty GUIDs, reject nil/malformed identities, and protect existing identities from mutation. A hidden subform `0` new-row sentinel is a form convention to consume before persistence, not a valid stored GUID. Preserve valid existing supported UUID versions during migration; do not regenerate them to enforce a new allocation preference.
4. Allocate missing new-row identities once using an appropriate secure GUID service. Keep retries and staged saves bound to that identity. Store and return the actual persisted identity; generic API creation can replace submitted GUIDs on the pinned compiler path below.
5. Configure the relationship's scalar filter, selector, query and save lookup as strings. Validate the target's existence, access and ownership before mutation. If an answer references a submission and also records its form, derive the form from the submission and reject conflicting inputs even when both GUIDs exist. Apply the invariant to every writer. Define the effect of parent deletion.
6. Use [modal relationships](modal-relationships.md) for select/edit/new flows and [normalized subforms](normalized-subforms.md) if the parent also edits Variants inline. A separate-table subform still requires the Variant Admin View and its normal model contract.
7. Seed parents first, capture persisted GUIDs, then create children. For coherent install SQL, verify both records and relations in a fresh install. Never use blueprint GUIDs or assumed local row numbers as seed relationships.

## Maintain existing numeric links

JCB can represent `variant.product_id → product.id`. Preserve an established numeric relationship when maintaining it. Keep its actual key type, index, selector, filters, access and deletion rules consistent. Converting existing data requires an explicitly authorized [GUID migration](guid-migration.md). If a new link needs a GUID absent from an existing target, identify the required migration before implementing that link. Do not silently introduce a numeric reference or rewrite the existing schema.

**Mixed schema example.** Suppose existing Product rows reference `supplier.id`, while Supplier already has an immutable `uuid` column. Preserve the Product link. For a new Shipment link verify that Supplier’s existing UUID values are valid, non-null and unique, then reference that same stable column from Shipment. Do not add a second Supplier identity. Match the actual column in the selector, lookup and join. Verify both selectors together. The [modal example](modal-relationships.md) uses a literal `guid` column. Inspect the target and controller before assuming its edit adapter supports another name. Test the new relationship on a second site where the supplier has a different numeric ID.

For a legacy cross-installation import, load or create the destination Product, build a typed source-to-destination ID map using an established stable identity, and resolve children through that map. Never import a source `product_id=17` on the assumption that destination row 17 is the same Product. If no unambiguous matching identity exists, obtain a domain decision instead of matching similar titles.

If an identified legacy consumer still needs `product_id` during migration, derive it on the server from the selected Product GUID. Reject conflicting dual inputs. Preserve existing valid row identities and verify the migration on a populated copy.

## Preserve identity through the save lifecycle

Define these expectations in the maintained model/domain service, then verify every entry path:

| Operation/input | Required application behavior |
| --- | --- |
| Create, GUID omitted/empty/null | Allocate once and return the persisted GUID |
| Create, valid supplied GUID under an import/API contract | Preserve canonically if authorized and unique; do not promise this before inspecting the generated path |
| Create, malformed/nil/duplicate GUID | Reject explicitly; do not silently manufacture a different imported identity |
| Edit, GUID omitted/empty/null | Preserve the stored GUID |
| Edit, supplied different GUID | Reject; canonical-equivalent formatting can normalize without changing identity |
| Save as Copy | Clear local identity and application GUID; allocate a new parent and apply an explicit child-copy policy |
| API PATCH | Distinguish omitted input from explicit null/empty and from hydrated stored values |

**Pinned implementation boundary:** JCB `6.x@037752c7e6599aa4cec900138dfb61af7ee4ba8f` emits `RecordKeyFix` before `php_before_save`. It restores stored GUIDs for existing numeric IDs, clears an API-create GUID, and replaces empty/invalid/nonunique GUIDs. Therefore later `$data['guid']` alone cannot establish what the caller submitted. This protects ordinary generated identity but does not implement the stricter import-preservation/rejection contract above.

Where the caller can supply an identity, validate the original input before normalization. Use [Field validation](field-validation.md) for form constraints. Enforce ownership and immutability in the shared operation for writers outside that form. Distinguish route selectors from submitted changes, authorize the target and preserve only the validated identity. Inspect the generated order and use the supported JCB hook for that caller. Keep any staged GUID through retries and clear temporary state in `finally`.

### Wire the native GUID hooks

**Every standard editable Admin View for a new component-owned entity must enable both hooks below.** Attach the persisted `guid` Field first. Generate only the row's own `guid`. A relationship such as `product_guid` must receive the existing target GUID. A hidden menu does not exempt an editable view.

Acquire [`setGUIDFormPower`](https://github.com/joomengine/packages/blob/4fd6ce1f2a11a478abb291d03a1a3b32ceeda5c9/src/custom_code/setGUIDFormPower/item.json), [`saveGUIDPower`](https://github.com/joomengine/packages/blob/4fd6ce1f2a11a478abb291d03a1a3b32ceeda5c9/src/custom_code/saveGUIDPower/item.json) and their referenced Super Powers from the configured catalogues. Use the actual records and dependencies, not token text alone or a second generator. The [Demo Country Admin View](https://github.com/joomengine/packages/blob/4fd6ce1f2a11a478abb291d03a1a3b32ceeda5c9/src/admin_view/6acc4069-1c33-4470-85a6-07bc9bb16d10/item.json) is a native example with both flags enabled.

| Enable on the Admin View | Put this in the matching code field | Purpose |
| --- | --- | --- |
| **Add PHP (getForm Method)** (`add_php_getform=1`) | `php_getform`: `[CUSTOMCODE=setGUIDFormPower]` | Prefill `guid` on a new or empty form. This does not persist the value. |
| **Add PHP (save Method - before data modeling)** (`add_php_before_save=1`) | `php_before_save`: `[CUSTOMCODE=saveGUIDPower]` | Recover the stored GUID when an existing row's submitted value is empty, and ensure the GUID reaching persistence is valid; generate a replacement when necessary. |

If either field already contains code, preserve it and place the block once in the correct context. On targets where generated key normalization runs first, the save block sees the resulting model data, not raw request input. The pair is for the ordinary Admin View lifecycle; it does not enforce a stricter import or API identity policy or run automatically in a write path that bypasses this model.

**Acceptance:** reopen the saved view and confirm both switches and references. Compile and inspect the generated model: both blocks must expand in their intended hooks and the `guid` column and its unique index must be present in the schema. On an installed Playground copy, create two records and confirm that their persisted GUIDs are nonempty and different. Edit and save one without changing its GUID. Then exercise the same model save with a blank submitted GUID on an existing record and confirm that its stored valid GUID is retained. Record compiled and installed evidence separately.

## Verify the whole path

Check every new table and relationship in the saved JCB records, compiled installer and installed database. Record each stage separately. Exercise the following cases with the real entities, using Product and Variant as the example.

- Create two parents and children. Reopen them and inspect the raw stored references and installed indexes. Verify each reference joins to the correct target's `guid` and the expected parent. For junctions check both endpoints and the junction's own GUID.
- When a modal is present, select, clear, reselect, edit and use linked-New. Check titles, filters and recovery of failed-save input.
- Attempt a malformed, missing or unauthorized parent, a valid but conflicting owner and an identity mutation. Verify errors and unchanged rows.
- Exercise omission/null/empty/uppercase/duplicate/create/edit/Copy cases through the actual administrator and enabled API/import paths. Verify Copy never adopts the original parent's children.
- For data exchange, import the graph on a second instance with different numeric IDs. Verify stable GUID linkage and any required legacy remapping.
- Test two simultaneous creates/imports against the uniqueness constraint; application prechecks alone do not prove race safety.

## Source and evidence limits

Inspected 2026-11-09 at JCB `6.x@037752c7e6599aa4cec900138dfb61af7ee4ba8f`:

- [Creator/Builders::configureDatabaseSchema](https://github.com/joomengine/Joomla-Component-Builder/blob/037752c7e6599aa4cec900138dfb61af7ee4ba8f/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Compiler/Creator/Builders.php): separate ordinary/unique indexes and GUID save-support registration.
- [RecordKeyFix::get](https://github.com/joomengine/Joomla-Component-Builder/blob/037752c7e6599aa4cec900138dfb61af7ee4ba8f/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Compiler/Architecture/Model/RecordKeyFix.php) and [ItemSave::get](https://github.com/joomengine/Joomla-Component-Builder/blob/037752c7e6599aa4cec900138dfb61af7ee4ba8f/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Compiler/Architecture/Model/ItemSave.php): generated identity normalization and hook order.
- [Extrusion/Resolver/Guid](https://github.com/joomengine/Joomla-Component-Builder/blob/037752c7e6599aa4cec900138dfb61af7ee4ba8f/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Extrusion/Resolver/Guid.php): supplied/derived blueprint identity; not an application backfill policy.

The contribution handover reports a stricter Clothing Store adapter and partial installed acceptance. This guide verifies the public source boundaries and specifies the required application tests; it does not independently certify those unavailable application archives or claim a new runtime pass.
