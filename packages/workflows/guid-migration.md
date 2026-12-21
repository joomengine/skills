# Migrate an existing application to GUID relationships

**Authority:** derived application guidance. This is a migration design and acceptance procedure, not a generic executable migration for arbitrary schemas. Use [application identities](application-identities.md) first. Package Init/Pull/Reset changes authoring definitions; it does not perform this runtime business-data migration.

## Inputs and maintained deliverables

Require the exact installed schema/version, entity and relationship inventory, every writer, identity validation policy, a privately retained restorable backup and a reviewed target schema. Inspect exported JSON/replay/payment references as well as relational columns. Check [what the schema checker already covers](extension-upgrade.md#choose-where-sql-belongs). Keep additional migration work in maintained JCB definitions, application Powers or installer hooks. Use versioned SQL only for a verified remaining transition. Never rely on an installed-only patch.

Keep numeric primary keys, Joomla asset/user/access identities, business values and historical snapshots. Use additive GUID columns and links first. Do not replace a live application's identity model merely because new projects recommend GUID relationships.

## Wire the native GUID migrator

Use this integration for a compatible ID-to-GUID transition, alongside the checks and recovery rules below. Read the compiled source as a reference, but author Fields, Powers, Custom Code and event settings in JCB. No new migration screen is needed. The [installer setup](https://github.com/joomengine/Joomla-Component-Builder/blob/dac8ea21d6969e706863026d3decd5a2746127c4/ComponentbuilderInstallerScript.php#L3286-L3291) scopes the component through the [component helper Power](https://github.com/joomengine/super-powers/blob/9cd980492bed4c8177a6e32b703641950ec93604/src/640b5352-fb09-425f-a26e-cd44eda03f15/settings.json) and calls the [migration factory Power](https://github.com/joomengine/super-powers/blob/9cd980492bed4c8177a6e32b703641950ec93604/src/f04c13b3-e24e-4cb5-b858-c4fe83c6f991/settings.json). The factory registers the [component Data provider](https://github.com/joomengine/Joomla-Component-Builder/blob/dac8ea21d6969e706863026d3decd5a2746127c4/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Service/Data.php#L30-L55), which resolves `Component.Data.Migrator.Guid` and injects the reusable `Data.Migrator.Guid`. That service does the conversion. The [component wrapper](https://github.com/joomengine/Joomla-Component-Builder/blob/dac8ea21d6969e706863026d3decd5a2746127c4/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Data/Migrator/Guid.php#L24-L88) owns the map. Merely changing the component option does not discover or retarget that map.

**Worked authoring example: a child record's Series reference.** Assume the old `entry.series_ref` contains numeric text IDs for records in `series`, and the release makes that same column a GUID relationship. In JCB, define the target Field/storage and generated reader/writer contract so the column can hold GUIDs before the postflight call. Keep the primary IDs. Ensure each parent has a valid GUID and each existing reference resolves without ambiguity. A basic same-column mapping passed to the reusable migrator has this shape:

```php
[
	[
		'table' => 'entry',
		'column' => 'series_ref',
		'linkedTable' => 'series',
		'linkedColumn' => 'id',
		'array' => false,
		'valueType' => 1,
	],
]
```

1. Keep that map in the component's own migration Power. Inspect the generic engine and [basic handler](https://github.com/joomengine/Joomla-Component-Builder/blob/dac8ea21d6969e706863026d3decd5a2746127c4/libraries/vendor_jcb/VDM.Joomla/src/Data/Migrator/Guid.php#L140-L233) against the compiler/runtime version you are targeting. The scalar handler reads and updates the same column. For a staged migration into a different column, keep the old link readable and implement just that deliberate copy/backfill in the component Power; do not pass a fictitious destination key to the generic mapping.
2. Use a component-owned wrapper and provider to resolve the shared migrator and apply the map. Reuse the Factory/Provider pattern and native Power dependency selection. Check the actual compiled namespace, service key and installed/installer autoloader. The wrapper must establish that the starting state and parent records are valid before applying required changes and verify the resulting references. A class check is not a success check. Do not assume the generic engine detects orphans, verifies all writes, or supplies a transaction or journal.
3. Use one Custom Code placeholder in **Joomla Component → Dash & Install → Add PHP in the postflight update (event) = Yes → PHP in the postflight update (event)**, after `[CUSTOMCODE=databaseSchemaCheckCall]`. The call sets component context if needed and delegates to the migration service. Use an explicit applicability check based on supported source state; a fresh install has no legacy rows. An already-current upgrade must not allocate another identity or write the same link again. Keep this source and required historical transitions available as long as their starting releases are supported.
4. Before calling the example proven, run the [release fixture](extension-upgrade.md#prepare-a-two-version-fixture) with your data: e.g. Series ID `12` with an existing GUID, and Entry ID `34` pointing to `12`. On B, compare both primary IDs and the unchanged title/data, verify the reference equals the original Series GUID, and exercise the generated form/query against it. Repeat the update and check no identity or link changed. Separately verify clean B install and an invalid legacy reference on a disposable copy. Record whether a failure produces a visible warning/error and what data persisted. These are acceptance steps, not a claim this example was run.

## Plan the entire graph before mutation

1. Stop **all** application writers: administrator forms, frontend, APIs, imports, workers, cron and webhooks. Joomla frontend offline alone does not establish this boundary. For an externally replicated database, include the actual replication/write topology in the plan.
2. Read the actual database/prefix and schema. Record row identities, existing GUIDs, relationships, unique constraints, collation/default/null states and affected serialized payloads. Distinguish absent identity from malformed nonempty identity.
3. Preserve valid existing GUIDs and canonicalize only their representation. Allocate secure random UUIDv4 values only for missing identities under the declared application policy. Reject duplicate-in-table GUIDs, nil/malformed values, orphan links and meaningful ID/GUID links that disagree. Uniqueness is typed by entity; a matching GUID in an unrelated table is not a valid parent.
4. Build a complete typed mapping from each old entity identity to its intended GUID. Resolve relationship targets through actual parent rows. If historical data requires SKU/order-reference matching, require an unambiguous proven association; deleted/reused business keys or similar names are not evidence.
5. Include embedded snapshots and idempotency/replay results in the plan. Rewrite identity references while preserving historical titles, prices, quantities, provider identifiers and business results. Do not refresh an old order from today's catalogue.
6. Persist the complete plan and newly allocated identities **before** applying them in a durable private journal. Bind it to the actual database/prefix, migration version and exact relevant before/after states. Do not publish it or include it in a public source PR; it can contain private business data.

The migration must stop before writes if the graph cannot be resolved. Do not partially allocate again after an uncertain run: recovery must reuse the same journal identities.

## Apply in explicit phases

| Phase | Action and success condition |
| --- | --- |
| Additive schema | Stage nullable identity/link columns through the maintained schema and migration path. Verify the actual schema after each DDL stage. |
| Backfill entities | Set planned canonical identities, preserving existing IDs and values |
| Backfill links/payloads | Apply the typed mapping to relationships and known serialized references; reject unknown shapes |
| Validate | Check uniqueness, parent existence, snapshots, compatibility mirrors and replay results against the plan |
| Harden | Enforce intended length/collation, UNIQUE/relationship indexes and final null/default rules only after data passes |
| Enable application | Install/use the matching maintained save/query/import/API contract, test it, then reopen writers |

Use a transaction for the compatible data phase where supported, but do not claim that it rolls back the entire installation. MySQL lists `ALTER TABLE`, other DDL and `LOCK TABLES` among [implicit-commit operations](https://dev.mysql.com/doc/refman/9.7/en/implicit-commit.html); inspect the deployed database/version's behavior. Framework calls can also cross the boundary. See [normalized subform save boundaries](normalized-subforms.md) before wrapping ordinary Joomla parent/Asset saves in a purported aggregate transaction.

Fresh installation and an already-migrated update are distinct paths. A fresh install needs a complete valid schema and coherent fixtures, not a fabricated legacy journal. An already-canonical update should verify that state without allocating identities anew. Do not overwrite upgraded data with fresh demonstration seeds to satisfy expected row counts.

## Resume or recover deliberately

- On interruption, keep writers stopped. Inspect the exact installed schema and data before choosing the next action; an exception is not evidence that prior DDL or data rolled back.
- Resume only if the state matches the journal's defined before-state, after-state or an explicitly supported intermediate phase. Reuse its original IDs/GUIDs and validate every completed phase.
- Treat unexpected drift as a stop condition. A journal replay proven immediately after migration is not permission to replay it after ordinary application edits.
- If safe continuation is impossible, restore the verified backup with its corresponding code and configuration, then validate the restored graph before reopening writers. Rehearse recovery in a disposable instance; possessing a backup file does not establish restoration.
- Make installer verification failures observable. Inspect the target installer's return/exception handling; do not rely on a success banner or a return value that its caller ignores. Never suppress broad SQL errors solely to make an update finish.

## Required acceptance

Test a copied old-version site with representative synthetic relationships and snapshots before production use. Record these as separate assertions:

1. Invalid GUID, duplicate, orphan, conflicting dual link and ambiguous snapshot each fail **before mutation**.
2. Existing valid identities and every numeric primary key/business value survive; missing identities are allocated once and relationships resolve to the intended typed parents.
3. Canonicalized schema has the actual expected indexes and rejects empty/duplicate persistent GUIDs.
4. Repeating the same operation without drift performs no new allocation and preserves the graph. Introduced drift is detected.
5. Failures after additive DDL and during data application have a documented, exercised resume/restore result.
6. Administrator, subform, API and importer reads/writes use the new relationship contract; compatibility mirrors cannot diverge.
7. Historical snapshots and payment/idempotency results retain their original business meaning.
8. Fresh install, upgraded install and subsequent update each pass their own checks. Two compilations retain every required migration, including any necessary historical SQL.

Deliver maintained source, migration version, artifact hashes, exact runtime versions and a sanitized result matrix. Keep the private journal/backup separate. The contribution handover's Clothing Store migration is a reported example of this architecture, with additional application-specific assumptions; the companion archives were not supplied to this documentation task, so their restore/replay/runtime claims are not independently certified here.
