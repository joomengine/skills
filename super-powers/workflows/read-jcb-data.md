# Build PHP classes like JCB's Data services

**Project policy:** for any new or substantially changed data-oriented Power, start by finding the native method that already does the work. Reuse that method at its existing boundary. Name the behavior that remains before writing a class. Choose a native Joomla/JCB editor, Dynamic Get, import or subform workflow first where it already owns the operation. A hook is not a reason to recreate the database, and an interface is not a reason to add a wrapper.

**Source baseline:** inspected 2026-11-28, JCB [6.x at bda95f4](https://github.com/joomengine/Joomla-Component-Builder/tree/bda95f45b2d07d75c33da7f15b25c9ccf86af38d) and [v6.2.0 at bb9b155](https://github.com/joomengine/Joomla-Component-Builder/tree/bb9b155f00c4ffd6de285de6fab9db4fec538ee8). The Data family, its core providers, and the Model and Database implementations discussed here were unchanged between those revisions. These are source-backed examples, not a claim that a new component has been installed or exercised. Use the [current target version](../../standards/version-policy.md) and inspect its actual Power definitions.

## Choose the method before choosing the class

| Need | Native owner and reason |
| --- | --- |
| Edit a record through the application form | Use the [native Admin View](../../packages/workflows/admin-authoring-patterns.md) or [Site Edit View](../../packages/workflows/site-edit-view.md). The generated controller/model owns the edit lifecycle. |
| Select, join, sort or paginate records for a view | Use [Dynamic Get](../../packages/workflows/dynamic-get.md). Do not fetch in a Template or replace a configured query with repeated single-row calls. |
| Read one record or one value by a known key in a service | Inject `ItemInterface`. Use `table('entity')->get($guid)`, or `value($guid, 'guid', 'title')` when only a scalar is needed. |
| Read records or one column for a set of known keys | Inject `ItemsInterface`. Use `get($guids)` or `values($guids, 'guid', 'id')` on the selected table. Use the collection operation instead of a lookup per key. |
| Make a domain write with a conditional state transition or several dependent changes | Keep the transition and result contract in the [owning service](design-a-service.md#apply-the-same-pattern-to-a-write-action). Use an appropriate conditional write or transaction. A generic insert-or-update is not a substitute for either. |
| Derive fields, their labels, storage or links | Use the [component Table Super Power](../../packages/workflows/import-fields.md#include-the-component-table-power). Metadata comes from JCB's definitions at compile time. It is not an MVC record Table or a query for live rows. |
| Import a row with parent and joined records | Use the existing [import composition](../../packages/workflows/translation-import.md#reuse-the-actual-power-roots). The mapping services own the mechanics; your feature owns aliases, accepted fields, required values, matching and business rules. |
| Save a complete related collection | Use the [normalized subform pattern](../../packages/workflows/normalized-subforms.md). Use `Subform` for one child collection and `MultiSubform` for a mapped tree. Neither is a partial-update API. |

## Follow a real lookup: File Type

[File Type::details](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/File/Type.php#L45-L125) has a useful boundary: given a GUID, look up one file-type record. The class owns the choice of table and its file-type policy, not SQL, field decoding or the construction of its collaborators.

The following is the pattern in the shipped class, with a short contract added. Read it as **one Power body**, not a separate file or a second implementation of `File.Type`:

```php
protected ItemInterface $item;

public function __construct(ItemInterface $item)
{
	$this->item = $item;
}

/**
 * Load the file-type definition for a known application GUID.
 *
 * @param   string  $guid  File-type row GUID, not a Power definition GUID.
 *
 * @return  object|null  The modeled record, or null when none is available.
 * @since   1.0.0
 */
public function details(string $guid): ?object
{
	return $this->item->table('file_type')->get($guid);
}
```

1. [The File provider](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/File/Service/File.php#L69-L104) injects `Data.Item` into the type service and also into the file manager. The class can be tested by supplying an `ItemInterface` test double; it doesn't need to start the Joomla container to choose a table and forward a GUID.
2. [Data Item::get](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/Item.php#L157-L195) forwards the filter to `Data.Load`. The [data action](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/Action/Load.php) selects the requested table, calls the database reader and models its response. The [database abstraction](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Abstraction/Database.php) supplies the connection and resolves component table names. These are separate decisions: which record the feature wants, how to query for it, and how to represent it in PHP.
3. [Model Load::value](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Model/Load.php) reads the field's `store` metadata and handles JSON and base64 on the way out. [Model Upsert::value](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Model/Upsert.php) performs the corresponding transformations on writes. [The shared Model base](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Abstraction/Model.php) owns the row/object/collection traversal and before/after validation hooks. Inherit that traversal; supply only the direction-specific hooks. In this path, decode/encode coverage comes from the chosen model, not from every storage mode mentioned in the Table metadata.

### Reproduce the wiring, not JCB core's namespace

- In the consumer Power's **Use Selection**, select the shipped `ItemInterface` (GUID `05744dd3-4030-4cf8-8dda-a93ab809b473`). Resolve the emitted type using the selected name or its explicit alias. The consumer *uses* this interface; it does not *implement* it. The shipped **VDM.Data.Item** Power (GUID `9206082e-a3f7-472e-98b2-de90d06cbdcd`) implements it and selects the action/database contracts it consumes. See the [shipped definitions](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/admin/sql/install.mysql.utf8.sql#L2232-L2249).
- Use the [save-time scaffold](design-a-service.md#1-save-and-inspect-the-constructor-scaffold) for eligible dependencies on an empty Power body. The constructor establishes dependencies. Put request handling, reading, and writes in named operation methods. Review the saved constructor: `use` imports a type; it does not instantiate it or register it in Joomla.
- Find the existing owning provider and Factory. [Data Factory](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/Factory.php), Power GUID `9d76b8dc-3883-4755-b11c-131d19ca8a53`, extends the [common Factory](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Abstraction/Factory.php). The base owns lazy lookup; the child registers Table, Database, Model and Data providers. [Data provider](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Service/Data.php) binds action/consumer service keys and builds dependencies explicitly. With `share()`, a service is reused **in its container**; another Factory can have another container. Don't create a Factory for each feature or resolve services repeatedly inside a loop.
- The existing provider's constructor call supplies `$container->get('Data.Item')`; don't assume resolving `ItemInterface::class` works without that binding. The shipped provider aliases **concrete** classes and service keys. Inspect the component's compiled imports and confirm that its Table binding contains *that component's* metadata, not the JCB builder's internal tables.

## Read what the write and collection functions actually promise

| Function | Why it exists and what the caller must know |
| --- | --- |
| [Item::set, action and id](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/Item.php) | One record takes a known `insert`/`update` choice or a lookup by the supplied key; the default key is `guid`. Without an explicit action the object needs that key. The action argument is caller-owned, never form input. `id()` takes the first tracked ID from the active write action, drains its bucket and returns `0` when no ID is available. It is not a fresh lookup or a substitute for checking the write outcome. |
| [Items::set, sort and ids](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/Items.php) | Batch matching queries existing keys together and partitions rows so the action layer can process inserts and updates separately. `ids()` merges, deduplicates and drains both tracking buckets. In the inspected source `set()` does not propagate each action's returned boolean or open a transaction. Use the proper success contract and verification for a required atomic write or a complete import. A lookup followed by a write is not an atomic upsert. |
| [Action Insert/Update](https://github.com/joomengine/Joomla-Component-Builder/tree/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/Action) and [Versioning](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Abstraction/Versioning.php) | The Data actions shape rows/objects through the model and hand the result to the database services. Database Insert and Update share Versioning, which extends Database and implements reusable history logic. Database Load and Delete need connection and table naming but not write history. This is inheritance for a real shared lifecycle, not a base class for every collaborator. |
| [Subform::get, set, process and purge](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/Subform.php) | The read shapes selected columns into repeated-field rows. The write obtains the existing indexes for the parent, normalizes submitted identities and binds the parent link; then it removes omitted rows and writes the submitted set. Pass a full, validated collection and the actual parent identity. Absent input and explicit clear must be handled deliberately in the caller. Use the linked [get/save example](../../packages/workflows/normalized-subforms.md#inspect-the-normal-reference), including the absent-field guard. |
| [MultiSubform::get, set and prepLinkValue](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/MultiSubform.php) | The wrapper validates the root map, resolves nested links, prepares child-link values and recurses through maps. It delegates collection persistence to `SubformInterface`, rather than rewriting child CRUD. Use it only for a real nested relationship; the [mapping reference](../../packages/workflows/normalized-subforms.md#use-multisubform-deliberately) gives the actual map and failure semantics. |
| [UsersSubform](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/UsersSubform.php), [Guid trait](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/Guid.php), [GUID migrator](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/Migrator/Guid.php) | The user-linked adapter implements the same subform contract but handles Joomla accounts and groups. Use it only when the feature really owns that user operation. The trait shares GUID behavior without a superclass; the separate migrator accepts configuration to convert old links. Migration and account policy are not responsibilities of ordinary CRUD. |
| [Power Item adapter](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/Power/Item.php) | Implements the same item contract as local Item and delegates local work, with JCB package-specific remote behavior. This is an example of substitution plus composition. Do not substitute it for ordinary local Data unless the caller explicitly needs those package effects. |

**Shared services are not stateless.** `table()` selects the active table on the same instance. Select it immediately before the operation, as in `$this->item->table('file_type')->get($guid)`. Two variables returned by `table()` on the same shared service do not represent independent selections. Read write IDs immediately when needed; the action buckets are shared, not isolated by table or caller. Keep caller-specific state in the operation. Author table names, key names and write actions from trusted component definitions or an explicit permitted set; authorize the operation before calling persistence.

## Carry the same design into an importer and a linked editor

**Import.** Start with [Import Mapper::set](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Import/Mapper.php#L74-L109): it converts the submitted column-to-target mapping into parent and joined field metadata using the generated Table. [The Import provider](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Service/Import.php#L100-L132) supplies the same `Data.Item` to both [ParentTable](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Import/ParentTable.php#L203-L249) and [JoinTables](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Import/JoinTables.php#L165-L191). These methods express different matching/linking decisions while using the same persistence path. For a new import, choose the parent and joined entities, expose their [Table-derived targets](../../packages/workflows/import-fields.md), then supply only the case-specific matching and validation. Check returned outcomes against the required import report; don't infer successful writes merely from nonempty input.

**Linked editor.** Begin with the Demo's shipped single-collection get/save pair in [normalized subforms](../../packages/workflows/normalized-subforms.md#inspect-the-normal-reference). Name the owner at each boundary: the child Admin View owns the schema, the parent model hook owns the submitted collection and parent context, and Data.Subform owns reconciliation. Add/remove child rows by editing the actual collection. When the requirement is to modify just one child and preserve its siblings, use the authorized child edit or a deliberately scoped record operation instead of treating a shorter collection as a patch.

## Refactor a whole feature before splitting classes

Take a fictional Library feature: staff edit a Lending record and its Loan Lines; a catalogue service reads those records; a separate archive export must preserve the stored base64 field and SQL NULL values exactly. First trace each existing caller through persistence and record its expected result. Then change the owning JCB records one path at a time.

| Operation and caller | Native owner and remaining feature code | Remove after callers have migrated |
| --- | --- | --- |
| Read a loan for application use | For a service looking up a known GUID, inject `ItemInterface` from the existing `Data.Item` binding. Let JCB model the stored fields. For known GUID sets, inject `ItemsInterface` and call `table('loan')->get($guids)` once. For ordinary view queries, prefer a configured Dynamic Get. Keep loan-specific policy and result handling at the feature boundary. | Obsolete generic raw lookup, hand-decoding, and per-GUID SQL loops from these paths. |
| Save loan lines from the Joomla editor | Author a separate Loan Line Admin View and real indexed `loan_guid` relation. Attach a non-database repeated Field to the parent, round-trip the child GUID, and adapt the [native get/save pair](../../packages/workflows/normalized-subforms.md#inspect-the-normal-reference): child table `loan_line`, link `loan_guid`, repeated field `loan_lines`, and the saved parent's GUID. The generated model owns the edit; `SubformInterface` owns full-collection reconciliation. Keep only loan-specific validation and any required failure handling at the owning boundary. | Parallel child CRUD, duplicate parent-link mapping, and synchronization code which the native collection save replaces. |
| Export exact storage rows | Inject JCB's lower-level `Database\LoadInterface` (the `Load` binding in the component's container, distinct from `Data.Load`) into the archive reader only. Select the required columns and scope the query to the authorized loan. Do not send stored bytes through application-model decoding or expose this reader as ordinary CRUD. | Shared exact-storage branches that were needed only for archive output. Keep this narrow exception when the archive contract requires it. |

For the first row, the relevant Power operation can be this small, assuming its caller supplies an already-authorized GUID:

```php
/**
 * Load the application representation of a loan.
 *
 * @param   string  $guid  Authorized loan GUID.
 *
 * @return  object|null  The modeled loan, or null when absent.
 * @since   1.0.0
 */
public function find(string $guid): ?object
{
	return $this->item->table('loan')->get($guid);
}
```

For the archive reader, use the [native Database Load signature](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Database/Load.php#L85-L105). Use an explicit projection and keep the export-specific representation at this boundary. For example, assuming `archive_note` stores base64 and the caller has authorized access to the loan:

```php
/**
 * Read the stored representation of one authorized loan for archival.
 *
 * @param   string  $guid  Authorized loan GUID.
 *
 * @return  array|null  Stored values without application-model transformation.
 * @since   1.0.0
 */
public function storageRow(string $guid): ?array
{
	return $this->load->row(
		['a.guid' => 'guid', 'a.archive_note' => 'archive_note'],
		['a' => 'loan'],
		['a.guid' => $guid]
	);
}
```

**Verify the refactor in the installed extension.** Compare known and missing GUIDs, then confirm a stored base64 value is modeled on the application path but unchanged in the archive, and that SQL NULL is not silently converted on the archive path. For the editor, verify absent input leaves children alone, an intentional empty collection clears only that loan's children, and a full edit retains the intended siblings. Induce a controlled child-save failure on a disposable test record and reload both tables. If the parent remains saved, report that outcome; if the feature promises all-or-nothing, verify the actual model, database and transaction path before claiming it. Follow [transaction placement](../../packages/workflows/normalized-subforms.md#place-the-transaction-correctly).

Finally check all remaining callers of the old paths, delete the superseded code in its authoritative records, and recompile. Do not make the ordinary lookup depend on the archival reader simply to share a folder or superclass.

## Review the next class before repeating the pattern

1. **Name its job in one sentence.** Identify inputs, return type, missing/empty results, errors and side effects. Keep transport, rendering and persistence outside a rule whose job is only to compute a result.
2. **Choose the smallest existing contract.** Implement an interface if the caller depends on a replaceable capability; extend a base only when related classes truly share an algorithm and defined variation points; inject a collaborator for another responsibility. A final implementation with an explicit constructor is a good default where no subclassing contract is intended.
3. **Trace one caller both ways.** Record the JCB declaration, owning hook/provider, dependency binding, generated import and what happens with real input. Read public and consequential private functions in order: the name and Joomla-style PHPDoc should explain why the function exists, not repeat its syntax.
4. **Check the real outcome.** For a lookup, use a known and missing GUID; select two tables in the same run and verify each result. For a batch, check the actual rows and report after mixed inserts/updates. For a subform, verify an omitted field leaves children alone, an intentional empty set clears only that parent's children, and adding one row preserves the intended siblings. Exercise only the paths you ship in the installed target; record source, static and runtime evidence separately.
