# Deliver and recover a JCB project

Choose the deliverable from the user's goal. A compiled extension, its editable blueprint, separately maintained Powers/Field Types and a full development-site archive preserve different things. Complete the requested build and checks before asking for an optional backup destination.

## Delivery choices

| Requested result | Deliver | Verify |
| --- | --- | --- |
| Install the extension | JCB-generated component/module/plugin installation ZIPs with version and checksum | Install into compatible Joomla and exercise the required behaviour. |
| Install a custom site design | Separate Joomla template ZIP and editable template source, with style, menu and module setup | Verify the installed style and its assignments independently of the JCB component; see [site shell handover](joomla-site-shell.md#verify-debug-and-deliver-by-owner). |
| Maintain it in another JCB instance | Packages blueprint plus identified external Power, Joomla Power, Field Type and other dependency repositories/revisions | Acquire into a fresh JCB instance, inspect the graph, compile, install and retest. |
| Continue with this complete Playground workspace | **Download → Complete site** portable ZIP | **Upload** the exact archive in an isolated workspace and verify files, records, relationships and behaviour. |
| Recreate the initial setup | Deployment recipe or Share link | Launch an independent installation; edited files/database are intentionally not transferred. |

A blueprint alone does not preserve Table-mode seed data: the inspected Packages exporter excludes the local `addtables` map and does not embed live rows as a Dump. Use deliberately stored Dump SQL for portable embedded blueprint seeds, or retain/restore the source database and mapping, for example through the complete workspace. See [Table versus Dump](../packages/workflows/initial-data.md#choose-the-source-and-deliverable).

Include only deliverables actually generated. A working source repository is not an installation ZIP; a compiled component does not preserve editable JCB records; a Share link does not back up a completed site.

For a Playground-built application requested for client review and continued editing, deliver the compiled runtime extension ZIPs **and** the complete-site ZIP. Include the editable project source when requested or already authorised. This lets the client install the extension on Joomla or use Playground **Upload** to inspect and continue the same JCB project. A text-only source checkpoint can preserve selected definitions and evidence, but is not automatically a complete authoring graph or independently reproducible build.

## Compile and retain installable packages

When the installer must ship application/reference data, follow [native initial data](../packages/workflows/initial-data.md). Configure each relevant Admin View with **Add MySQL install → Table**, review its column map and compile the populated source tables. Inspect the generated install SQL and prove the records on a fresh consumer, not an update of the authoring site.

Use the actual root's compiler operation and inspect every warning/error. Download each requested extension package through JCB or a verified MCP artifact flow. Record filename, extension version, target Joomla/PHP, source commit/root identity, dependencies and SHA-256. Test installation and the user's actual use cases; successful compilation alone cannot prove payment, shipping, authorisation or stock-synchronisation behaviour.

In Playground, follow the [package-retention procedure](../testing/playground/README.md#6-compile-inspect-install-and-run), including the Code file-download fallback when the embedded compiler link does not produce a file. Retain the artifact before an installation action removes its temporary copy.

Preserve maintained source for every correction. A generated PHP edit in JoomEngine Code must return to the appropriate JCB code field, Power definition, asset source or compiler before the next compile can reproduce it. Record any external integration still requiring the user's account or configuration rather than presenting a simulated result as live acceptance.

Separate runtime dependencies from build prerequisites. A webservices plugin used by the application belongs with the runtime delivery; a compiler plugin used only by JCB belongs in the build instructions and a separate installer. Verify the target Joomla consumer has every needed library and asset: a dependency available on the JCB authoring site is not proof it is packaged for the client. Follow [compiler plugins](../packages/workflows/compiler-plugins.md) and [libraries/assets](../packages/models/libraries-and-assets.md).

## Back up editable blueprints and supporting entities

If the user already supplied authorised repositories and branches, use them. Otherwise, after the build is concrete, offer an editable-source backup and request only the desired destinations and missing write access. The user may choose the installation ZIP alone. Use private credential entry, with temporary/restricted tokens when available; do not request tokens in ordinary chat.

Follow [GUI authoring and source Push](../packages/workflows/author-in-playground.md). Record separate read/write branches and inspect **all effective writable destinations** before pushing. A selected component does not guarantee a single target repository. Package export is several remote writes and can partially fail.

Treat supporting entity exports explicitly:

1. Preserve unchanged public dependencies as external references with their canonical identities, actual read sources, order and revisions. They do not all need copies in the user's repository.
2. Export project-owned or adapted Super Powers to the intended Power repository; preserve `settings.json`, `code.power`, indexes and consistent derived representations. Do not put them into a fabricated package `src/power` tree.
3. Use the relevant model's actual export operation for project-owned Joomla Powers, Field Types or Snippets. Confirm it exists in the installed release and inspect every effective writable connection for that target. A component Push message alone does not prove all separate catalogues were exported.
4. Inspect remote changes, dependency closure, source attribution and absence of credentials. Use the model validators and acquire into a clean JCB instance with the intended repository order. Compile and exercise the restored project.

Deliver the root GUID/key, repositories, branches, exact tested commits, dependency list, required target versions and verification outcome. Never equate a bare repository link with a proven portable blueprint.

## Preserve and restore a complete Playground site

Use the [canonical Playground guide](../testing/playground/README.md) with the current installation. The [source ledger](../testing/playground/sources.md) records the inspected export, archive and Upload implementations; its dated revisions are supporting evidence, not required runtime versions.

1. Save intended editor buffers and submit intended JCB/database changes. Keep the owner tab open until export completes. Do not require a successful Playground persistence operation before download: post-PR #24 live persistence is automatic and **Save** saves the deployment recipe. If persistence has failed, preserve the running site and follow [storage recovery](../testing/playground/storage-recovery.md); attempt the complete live download before reset, Stop, reload or cleanup.
2. Download **Complete site** using the [capture, trigger and retain sequence](../testing/playground/README.md#download-and-retain-an-artifact). It includes `site/`, `database.sql`, `database.ndjson` and `export.json`, together with deployment material. The current importer requires those root-level files and installed Joomla files; preserve the generated layout. Verify the archive exists and retain its checksum. Files-only and SQL-only downloads are partial alternatives, not this portable site.
3. Inspect the archive's intended sharing scope. Complete exports preserve Joomla account data and known sandbox administrator details; JCB repository tokens and other application secrets can also be present in database records. Remove temporary write tokens from the saved site before producing a distributable export and use test data. A complete archive is not automatically safe for a public repository.
4. Use Playground **Upload** with the exact complete-site ZIP. It restores the full archive without replaying the original installer commands. Upload prepares and saves the incoming runtime before adopting it; preserve any destination work first. If that first save fails, the incoming runtime is not adopted and is cleaned up, so a ready message alone is not a successful restore. Identify the remaining active site using the [restore failure distinction](../testing/playground/storage-recovery.md#distinguish-active-persistence-from-an-incoming-restore). Use a clean browser profile/context for an independent restoration test, not merely another tab sharing the same origin storage. The current importer verifies the payload hash when available; older complete exports without it are accepted with a notice.
5. Verify the restored Joomla/JCB versions, [administrator login](../testing/playground/administrator-recovery.md), project root, representative Fields/views/relationships, custom Power code, database contents, files and initial route. Check application GUIDs and parent-child links against the exported state, independently of local numeric IDs. Reopen an editor, save a controlled change, and reload it. Compile and test a representative consumer from the restored source, including required compiler prerequisites. Check that unwanted credentials have not reappeared.
6. Retain the original and restored evidence. If Upload fails, preserve the error/archive, inspect whether it is the expected complete export and keep the original site; do not reset the only copy.

For conventional hosting, use the archive's `DEPLOYMENT.md`: provision compatible PHP/MariaDB, upload files, import SQL, configure destination database/paths and verify the installation. A successful Playground restoration is not a native-host compatibility test.

## Store the complete archive in Git when requested

Uploading a complete-site archive to an authorised repository is an artifact-storage operation, separate from JCB blueprint Push. Preserve the exact ZIP and its checksum with a short restore instruction and source/runtime receipt; select a private destination for private state. Check repository/file-size constraints and use an appropriate authorised release/large-file facility where required.

Do not promise that a forge's **Download ZIP** of an arbitrary expanded Joomla checkout can be uploaded directly to Playground. Forge archives commonly add a wrapper directory and do not create the required database and export metadata. If the repository stores the complete-site ZIP, the recipient downloads that inner ZIP and supplies it to Playground **Upload**. Restoring the exact artifact is the acceptance test. There is no verified one-button Playground “push entire site to Git” operation in this inspected release; use the available repository tools to publish the downloaded artifact when authorised.

## Completion contract

Deliver a complete, stable, runnable Joomla extension ready for deployment on the agreed target. Finish the requested behavior and its real integrations, keep the authoritative JCB graph and Power source consistent, and supply the final compiler-produced installers with their required runtime dependencies. Verify installation and the application's agreed acceptance cases. For a requested Playground handoff, supply the Complete site archive and verify that it opens independently with the project and its data intact.

Before packaging authored behavior, complete the [maintained-source and generated-output review](../standards/authored-code.md#review-the-maintained-source-and-its-result). For components, [verify the ownership and GUID rules](../packages/workflows/component-architecture.md#demonstrate-compliance). Follow each custom action through any Power to its stored changes. Check actual keys and exercise the native editor. A working install does not replace these checks.

Give the recipient practical installation, configuration and continued-maintenance instructions. Resolve build failures in maintained source and regenerate the affected artifacts. If a skill gap prevents the expected result or forces a workaround, [report it in the Skills repository](../testing/reporting-issues.md) and continue the recovery workflow; the feedback becomes input to the next skills improvement.

## Completion receipt

For each applicable component architecture rule report Pass, Fail, Unverified or Approved exception with supporting evidence. For each Custom Admin View, report the remaining need and verified writes. A verified [specialised interaction](../packages/workflows/component-architecture.md#decide-what-still-needs-a-separate-screen) within policy counts as Pass. Identify any owner-approved departure and its scope. Correct failures before claiming compliance. Never count missing evidence, an exception or a successful compile as a pass for an untested rule.

For [component releases](../packages/workflows/extension-upgrade.md), identify the saved and compiled version, installer checks exercised, any exceptional migration and whether each URL is a development default or a verified release destination. Keep development ZIP delivery separate from production publication and update discovery.

Report what was delivered, how to consume it, source/root identities, target versions, hashes and the checks actually performed. Keep acquisition, compilation, installation, runtime, blueprint read-back and whole-site restoration results separate. If a user declines source backup, has not supplied write access, or a runtime feature remains unverified, record that boundary accurately without withholding independently completed deliverables.

Distinguish **exported** from **restored**, **same-site repeat compilation** from **clean-source reconstruction**, and **source/test inspection** from **installed acceptance**. Keep the exact artifact tied to each result; later progress does not retroactively turn an earlier failed package into a pass. Give the recipient short concrete instructions: install the runtime ZIPs in Joomla, or open Playground and Upload the named complete-site ZIP; identify where the component and JCB source appear after restoration.
