---
name: joomengine-jcb
description: "Build complete, stable, runnable Joomla extensions from user requirements with the latest Joomla Component Builder (JCB), ready for deployment on the agreed target. Route application requests through reusable blueprint entities, PHP Powers, repository discovery, authorized MCP or Playground authoring, compilation, testing and final delivery. Also use for maintaining extensions, individual Powers, Field Types, Snippets, Packages and their sub-models."
---

# JoomEngine JCB skills

Read [AGENTS.md](AGENTS.md) for the operating contract. Identify the requested artifact, supported Joomla/JCB/PHP versions and supplied project before editing. Read the selected module's scope and verification status. Load references only for the affected fields or relationships.

For a new build from a brief or documentation, start in [Playground with JCB + MCP](https://playground.joomengine.org/?deploy=jcb-mcp&start=0). Resume a supplied Playground package or an explicitly selected site in place. Follow [workspace selection](workflows/mcp.md#choose-the-current-implementation) for existing Joomla, local Docker or Desktop. Unless the user requests a different result, return a verified, editable **Complete site** ZIP with [instructions to reopen it](workflows/delivery.md#preserve-and-restore-a-complete-playground-site).

**JCB-native boundary:** new builds begin with JCB records, not externally hand-coded components or scaffolds later fed to Extrusion. Reserve Extrusion for genuinely pre-existing migration inputs. Keep implementation in JCB's authoring and compilation architecture. Independently maintained application code, plugins, modules or override packages that bypass it require explicit user authorization. Prefer the native path for reproducible builds and reusable source; [the boundary and its benefits](standards/authored-code.md#keep-implementation-inside-jcb) cover Powers, JCB-authored plugins/modules and supported assets.

**Before writing custom code:** identify the native record or hook that owns the behavior and the generated scope it reaches. Follow the [code placement and review standard](standards/authored-code.md#choose-the-native-owner-before-writing-code). A working screen does not excuse misplaced logic or hand-patched output. For frontend builds, [keep the site shell in Joomla](workflows/joomla-site-shell.md) and render only component content through JCB. For defects, [fix the owning source and remove obsolete workarounds](standards/authored-code.md#fix-defects-at-their-source).

**Before designing component tables, screens or PHP**, apply the [mandatory component architecture](packages/workflows/component-architecture.md) and its [native feature decisions](packages/workflows/component-architecture.md#native-feature-decisions). Start with the applicable native capabilities and their required records, not a predesigned generic PHP solution. Every component-owned table needs a standard Admin View. Decompose the task and combine native features there first. Keep ordinary editing and saving there. Use Custom Admin Views for presentation, coordination or a specific interaction the standard composition cannot meet. Document the gap and limit writes to that purpose. Complexity alone never justifies rebuilding an editor. Require an immutable, unique application GUID on each new entity and use the target row GUID for every new application link. Preserve Joomla numeric primary keys. Only explicit project-owner exceptions can change these rules. See the [concept map](architecture/concepts.md).

Carry the application through the [completion contract](workflows/delivery.md#completion-contract). Resolve the latest JCB at execution time under the [version policy](standards/version-policy.md); source hashes in research references are not runtime requirements. Use the canonical [Playground guide](testing/playground/README.md) for browser authoring, starting with its [browser operating procedure](testing/playground/README.md#operate-the-browser).

Let JCB do the routine generation. Start from complete reusable features in the [reference catalogue](examples/reference-patterns.md), acquire their required records, and adapt only what the application needs. Check that reused entities and their actual write paths meet the same rules.

| Task | Entry point |
| --- | --- |
| Turn an application request into a working extension | [Request-to-extension workflow](workflows/request-to-extension.md) |
| Choose native features, their owners and remaining code before designing a component | [Native feature decisions](packages/workflows/component-architecture.md#native-feature-decisions), [implementation choice](packages/workflows/component-architecture.md#choose-the-implementation-before-writing-php), [runtime placement](packages/workflows/component-architecture.md#place-work-at-the-trigger-that-needs-it) |
| Reuse or adapt existing entities and their relationships | [Entity reuse](standards/entity-reuse.md) |
| Implement GUID application relationships, modal selectors or migrate existing IDs | [Application identities](packages/workflows/application-identities.md), [modal relationships](packages/workflows/modal-relationships.md), [GUID migration](packages/workflows/guid-migration.md) |
| Configure dashboard shortcuts or build native frontend editing | [Dashboard and menus](packages/models/component.md#choose-dashboard-shortcuts-by-work-frequency), [frontend create/edit](packages/workflows/site-edit-view.md) |
| Set up conditional fields, menu overrides or native admin actions | [Everyday authoring](packages/workflows/admin-authoring-patterns.md) |
| Enforce a field constraint on save | [Native Field validation](packages/workflows/field-validation.md) |
| Replace a generated administrator class or distinguish a raw layout | [Administrator Power replacement](super-powers/workflows/replace-administrator-class.md) |
| Open a related Admin View editor and return to the originating record | [Return to origin](packages/workflows/return-to-origin.md) |
| Configure or verify a frontend Component Site Router | [Site Router workflow](packages/workflows/site-router.md) |
| Set up a component’s first build, installer checks, SQL, versions, update server and changelog | [Component release workflow](packages/workflows/extension-upgrade.md) |
| Test an upgrade or maintain modules, plugins, routing and CLI | [Extension upgrade](packages/workflows/extension-upgrade.md), [extension toolchain](packages/workflows/extension-toolchain.md) |
| Create Joomla users in a component form and assign groups | [Native user-creation subform](packages/workflows/user-creation-subform.md) |
| Connect Admin Views to Joomla privacy requests, export and removal | [Native Privacy integration](packages/workflows/privacy-integration.md) |
| Save repeated form rows to their own tables and Admin Views | [Normalized subforms](packages/workflows/normalized-subforms.md) |
| Load structured page data and compose reusable presentation | [Dynamic Get recipe](packages/workflows/dynamic-get.md), [presentation models](packages/models/presentation-and-queries.md) |
| Make interface strings translatable and export/import component translations | [Language strings and multilingual components](packages/workflows/language-strings.md) |
| Add managed file uploads, image cropping and display | [Files and images recipe](packages/workflows/media-files.md) |
| Find complete reference features to pull and adapt | [Demo, Service Directory and JCB patterns](examples/reference-patterns.md) |
| Trace a GUI code field or improve authored source quality | [Compiler tracing](packages/workflows/debug.md#trace-a-gui-code-field), [authored code](standards/authored-code.md), [native coding recipes](examples/native-code-recipes.md) |
| Choose package acquisition, Extrusion, immediate or staged data import | [Import router](packages/workflows/imports.md) |
| Understand Init, Pull, Reset and Push across repository categories | [Repository operations](standards/repository-operations.md) |
| Maintain reusable Custom Code blocks and arguments | [Manual Custom Code](packages/workflows/custom-code.md), [last-resort automation](packages/workflows/custom-code-automation.md) |
| Add custom PHP behaviour and choose administrator/site/library placement | [PHP customization](super-powers/workflows/customize-extension.md) |
| Design and wire a reusable service in JCB | [Native service example](super-powers/workflows/design-a-service.md): Power editor scaffold, Joomla DI provider and Factory, Dynamic Get and Template |
| Reference Joomla classes through JPK mappings | [Joomla Powers skill](joomla-powers/SKILL.md) |
| Connect to a cloud browser, client browser or JoomEngine Desktop | [Playground MCP connections](testing/playground/agent-connections.md) |
| Choose a workspace, install JCB or connect an existing Joomla site | [MCP setup and execution](workflows/mcp.md) |
| Ship initial/reference data in a component installer | [Native Table/Dump initial data](packages/workflows/initial-data.md) |
| Deliver installable ZIPs, blueprint source or a portable site | [Delivery](workflows/delivery.md) |
| Follow a complete application example and its acceptance cases | [Worked scenarios](examples/README.md), [independent-agent acceptance](testing/scenarios/README.md) |
| Author or maintain reusable PHP Powers | [Super Powers skill](super-powers/SKILL.md) |
| Define field metadata, properties and defaults | [Field Types skill](field-types/SKILL.md) |
| Maintain reusable view source and its classifications | [Snippets skill](snippets/SKILL.md) |
| Build or maintain a component, module or plugin blueprint and its records | [Packages skill](packages/SKILL.md) |
| Find one package sub-model or serialized field | [Model routing](packages/models/README.md), [contract inventory](packages/model-contracts.json) |
| Locate wider JCB blueprint concepts | [Architecture map](architecture/README.md) |
| Author, test or export in browser-hosted JCB | [Playground skill](testing/playground/SKILL.md) |
| Select environment versions and deployment parameters | [Playground configuration](testing/playground/configuration.md) |
| Discover maintained core mirrors or reduce GitHub reads | [Repository network](standards/repository-network.md) |
| Locate official repository families and indexes | [Ecosystem repository catalogue](registries/ecosystem-repositories.json) |
| Run static checks | [Tools](tools/README.md) |
| Report instructions that fail to produce the requested extension | [Skills feedback loop](testing/reporting-issues.md) |
| Introduce another model or sub-model | [Module authoring standard](standards/module-authoring.md) |

Trace maintained source through imported records, a real consuming blueprint, generated output and installed behaviour. Use Playground by default for authorized implementation validation when supported browser access is available. Respect explicit opt-outs and record each failed, blocked or unrun stage separately.

Preserve the identity of existing items; allocate new identities under the selected model's rules. Resolve references against current authoritative catalogues without flattening repository precedence. Reuse Joomla facilities and existing Powers before adding another implementation.

Before claiming compliance, [verify the real editor, write path and stored links](packages/workflows/component-architecture.md#demonstrate-compliance). A successful build alone cannot establish them.

Keep source changes and delivery evidence reviewable on the requested branch. When following the skills fails to produce the desired outcome, report the problem in `joomengine/skills` through the [feedback workflow](testing/reporting-issues.md), and continue supported recovery toward completion. Upstream JCB implementation reports follow the separate human-submission procedure in that guide.

Keep the complete distribution under `joomengine-jcb` when registering it as an Agent Skill; follow [loading and distribution](standards/skill-loading.md). Nested model entries rely on shared resources in this distribution. Skill loading does not supply browser tools, credentials or authorization, and automatic discovery depends on the actual client.
