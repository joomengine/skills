# Package workflows

Start with the [package contract](../specification.md), then choose the task below. A package repository holds a shared graph of JCB authoring records and assets. A component is one root into that graph; a successful operation on its root alone does not establish a complete application.

| Task | Procedure | Required result |
| --- | --- | --- |
| Start from an empty repository | [Create a repository](create-repository.md) | Indexed, reviewable source graph with declared external dependencies |
| Build through JCB's browser editor and export source | [Author in Playground and Push](author-in-playground.md) | Saved JCB graph, inspected candidate-branch export, and fresh-instance acquisition |
| Change an existing component or shared record | [Maintain a package graph](maintain.md) | Stable intended identities, updated relationships and affected-consumer checks |
| Explain a missing record, failed import or generated defect | [Debug integration](debug.md) | Reproducible failure traced to the responsible representation |
| Configure a Component Site Router | [Site Router](site-router.md) | Editable route configuration, compiled router and installed URL round trips |
| Generate and verify Joomla frontend create/edit | [Native Site Edit View](site-edit-view.md) | Native form, real ownership and state policy, tested save/cancel and denied access |
| Use conditional fields, menu options or native admin actions | [Everyday authoring](admin-authoring-patterns.md) | Saved and consumed settings, not just displayed controls |
| Open related edit/create forms and return to the initiating Admin View | [Return to origin](return-to-origin.md) | Native Joomla task, generated receiver and verified round trip |
| Design meaningful dashboard shortcuts and administrator navigation | [Dashboard and menus](../models/component.md#choose-dashboard-shortcuts-by-work-frequency) | Only the intended tiles and menu entries, with independent access checks |
| Configure the first component release | [Installer and release defaults](extension-upgrade.md) | Both installer routes wired, release row saved, XML feed and ZIP URL checked separately |
| Preserve records during an extension upgrade | [Two-version upgrade](extension-upgrade.md) | Retained A/B artifacts, observed schema and rows after upgrade, reinstall and clean install |
| Maintain modules, plugins, routing, lifecycle hooks and CLI | [Extension toolchain](extension-toolchain.md) | Source-owned changes and checks in the exact installed consumer |
| Move to another supported Joomla/JCB/PHP target | [Migrate the target](migrate-target.md) | Explicit compatibility changes and fresh-install/upgrade evidence |
| Accept a candidate | [Validate and integrate](validate-and-integrate.md) | Separate structure, acquisition, export, compilation, installation and runtime results |
| Plan component tables and editors | [Component architecture](component-architecture.md) | Combine standard features first. [Compare three designs](admin-authoring-patterns.md#one-editor-three-requirements) and verify the scope of each operation. |
| Implement required GUID relationships | [Application identities](application-identities.md), [modal controls](modal-relationships.md) | Stable row keys, coherent selectors and normal Joomla ACL/edit routing |
| Convert an existing application's relationships to GUIDs | [GUID migration](guid-migration.md) | Preserved identities/history, recoverable migration and verified graph |
| Persist subform rows outside the parent table | [Normalized subforms](normalized-subforms.md) | Child Admin Views, real get/save services, explicit ownership and failure behavior |
| Load structured page data and nested collections | [Dynamic Get](dynamic-get.md) | Generated retrieval with an explicit result shape consumed by Templates and Layouts |
| Add managed uploads, cropping and display | [Files and images](media-files.md) | Complete Files/File Types feature, handlers, assets and rendered images |
| Reuse a working feature from an existing blueprint | [Reference patterns](../../examples/reference-patterns.md) | Acquired and adapted records with the complete required dependency graph |
| Maintain one block across consumers with per-use arguments | [Manual Custom Code](custom-code.md) | Correct saved block/callers, inspected expansion and affected-consumer tests |
| Override generated code only when normal mechanisms cannot meet the need | [Hash automation](custom-code-automation.md) | Justified exception, captured source, repeat compilation and verified recovery |
| Locate a GUI code field in generated output | [Compiler tracing](debug.md#trace-a-gui-code-field) | Identified source slot, source correction and regenerated output |
| Choose the correct import operation | [Import router](imports.md) | A deliberate choice among package acquisition, schema harvest and application import |
| Harvest supported existing extension source | [Extrusion](extrusion.md) | Reviewed saved graph and generated-schema comparison, including lossy conversions |
| Apply a file synchronously | [Immediate import](immediate-import.md), [translation reference](translation-import.md) | Real shared importer composition with a defined application commit policy |
| Process a queued import | [Staged import](staged-import.md) | Queue, actual processor, failure/retry and worker coordination policy |
| Activate a compiler correction or retained SQL prerequisite | [Compiler plugins](compiler-plugins.md) | Installed/enabled/selected build prerequisite and repeat compilation |
| Ship application data on first installation | [Native initial data](initial-data.md) | Table-mode snapshot in the installer, reviewed mappings and verified fresh-consumer records |
| Publish Packages and Powers | [Publication preflight](publication-preflight.md) | Audited destinations, distinct exports and remote readback |

**Project policy:** use [Playground](../../testing/playground/README.md) by default for authorized implementation testing on a supported target. It is also a practical authoring environment: create Fields, Views and the Component with JCB, then use the package Push path to export their graph to an authorized candidate branch. The [configuration guide](../../testing/playground/configuration.md) governs setup, supported versions, persistence and browser limitations. A documentation-only task does not imply running every live operation.

The procedures describe the inspected JCB `6.x` contract at `408703a857ad937479b1e28de7f693af178dcc83`. Compare the installed version before using a named action. [Package sources](../sources.md) identify implementation authority; [package verification](../verification.md) records actual results. Examples, expected results and prescribed acceptance cases are not completed test evidence.

For interface text, use [Language strings and multilingual components](language-strings.md): author every string, compile/collect, configure languages, filter/export, translate/import, then recompile and verify the installed result.

## Operation scopes that govern these workflows

Read the shared [repository operations overview](../../standards/repository-operations.md) first when distinguishing content categories, connection registration, Init, Pull, Reset and Push. It includes the later alpha2 source review; the pinned table below retains its original alpha1 evidence scope.

The component list is `index.php?option=com_componentbuilder&view=joomla_components` in JCB administration. Use its supported authenticated UI with normal permissions and request tokens; the task names below identify source behaviour, not unauthenticated links to invoke.

| Action | Inspected route | Scope and limitation |
| --- | --- | --- |
| Init | `joomla_components.initPowers`; selection `power=Component`, `target=Joomla Components` | Chooses a repository and remote roots. Calls initialization without force. An existing local record is skipped before its remote dependencies are read. |
| Pull | `joomla_components.pullPowers`; the corresponding pull selection | Uses the selected repository with `force=true`. The same repository and force flag propagate to queued package records/assets. This is not general ordered federation across all configured repositories. |
| Reset | `joomla_components.resetPowers`; edit controller also has `joomla_component.resetPowers` | Resolves selected local record IDs to repository keys, then uses configured remote order/read branches. Recurses through declared inward/direct-child dependencies, not ordinary outgoing references. Asset refresh has its own path. |
| Push | `joomla_components.pushPowers`; edit controller also has `joomla_component.pushPowers` | Serializes selected local roots and discovered dependencies/assets. Generic package export targets every effective package repository having a nonempty write branch other than literal `default`. It is not restricted to the source previously selected for Init/Pull. |

The following additional list controllers were inspected at the same revision. Each exposes `.initPowers`, `.pullPowers`, `.resetPowers` and `.pushPowers` with its own entity and selection area; for example `fields.pullPowers` selects concrete package Fields, not Field Type catalogue entries. Use the real list for an independently refreshed dependency.

| List/controller prefix | Builder entity | Selection `power` |
| --- | --- | --- |
| [`joomla_modules`](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/admin/src/Controller/Joomla_modulesController.php) | `joomla_module` | `JoomlaModule` |
| [`joomla_plugins`](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/admin/src/Controller/Joomla_pluginsController.php) | `joomla_plugin` | `JoomlaPlugin` |
| [`admin_views`](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/admin/src/Controller/Admin_viewsController.php) | `admin_view` | `AdminView` |
| [`fields`](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/admin/src/Controller/FieldsController.php) | `field` | `Field` |
| [`libraries`](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/admin/src/Controller/LibrariesController.php) | `library` | `Library` |

Owned child records are traversed through their parent and retain the parent-key contract. Do not invent separate UUIDs or toolbar routes from their filenames. For other standalone models, consult the relevant model/source reference and actual controller before extending this routing table.

Missing remote handlers can be skipped by the builder. In particular, a package `fieldtype` dependency is not proof that the separate Field Type service imported it. Prepare external types through the [Field Type workflow](../../field-types/workflows/validate-and-integrate.md); resolve Power tokens through their own catalogues and compiler path. An `added` result is not a substitute for inspecting the saved row: the inspected initialization logger does not check the return from the local setter before logging that category.

**Push requires a destination audit.** Before authorizing the actual button press, make its graph and all effective writable destinations concrete. If publication is already authorized, proceed after this preflight without asking again. In a disposable test instance, clear unintended write branches or exclude the connections from the effective configuration. Merely selecting a candidate on a previous screen does not narrow Push. Record destination host/owner/repository/branch and starting commit without credentials. See [the complete authoring procedure](author-in-playground.md).

## Pinned operation evidence

- [Component list controller](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/admin/src/Controller/Joomla_componentsController.php) and [edit controller](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/admin/src/Controller/Joomla_componentController.php): permissions, selection routes, local-ID conversion and builder calls.
- [AJAX model](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/admin/src/Model/AjaxModel.php#L6764): `initSelectedPackages` and `pullSelectedPackages`; [builder getter](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Package/Builder/Get.php): recursive selected-repository propagation, missing services and restricted Reset traversal.
- [Shared getter](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/libraries/vendor_jcb/VDM.Joomla/src/Abstraction/Remote/Get.php): existing-local skip, read branch and result logging.
- [Builder setter](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Package/Builder/Set.php) and [shared setter](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/libraries/vendor_jcb/VDM.Joomla/src/Abstraction/Remote/Set.php): graph export, write-branch gating, default `targetRepo=true`, per-file writes and success scope.
- [Package repository configuration](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Package/Config.php) and [repository form](https://github.com/vdm-io/Joomla-Component-Builder/blob/408703a857ad937479b1e28de7f693af178dcc83/admin/forms/repository.xml): content target `4`, configured/fallback sources, read/write branches and credential fields.

These are verified implementation behaviours. The workflow ordering, preflight checks, compatibility matrix and evidence requirements are project guidance derived from them.
