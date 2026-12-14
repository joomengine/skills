# Choose a workspace and connect MCP to an existing Joomla site, Docker or Desktop

Start with the user's project. Use [Playground](../testing/playground/README.md) by default for new work. Keep the same JCB authoring, identity, reuse and validation rules in every environment.

## Contents

- [Choose the current implementation](#choose-the-current-implementation)
- [Run locally with Docker or Desktop](#run-locally-with-docker-or-desktop)
- [Set up the Joomla side](#set-up-the-joomla-side)
- [Connect and discover actual capabilities](#connect-and-discover-actual-capabilities)
- [Add JCB to an existing Joomla site](#add-jcb-to-an-existing-joomla-site)
- [Author, acquire and compile](#author-acquire-and-compile)
- [Use MCP with Playground](#use-mcp-with-playground)
- [Failure recovery and acceptance](#failure-recovery-and-acceptance)
- [Source evidence](#source-evidence)

## Choose the current implementation

The [public guide](https://mcp.joomengine.org/mcp) provides read-only Streamable HTTP tools. Call `playground_guide` to choose a workspace, `deployment_catalog` and `deployment_schema` for public setup data, and `skills_search` with public keywords. Use `skills_read` with a returned URI and follow `nextOffset` until complete. Start with `joomengine://skills/SKILL.md`. Keep site addresses, private requirements, files and credentials out of these calls. Only a browser or a separately connected client can operate the site.

| User input | First action |
| --- | --- |
| Brief, documentation or new project | Open [JCB + MCP](https://playground.joomengine.org/?deploy=jcb-mcp&start=0) in an isolated browser and click **Launch**. With the local `@joomengine/mcp` client, `workspace_open` with `{"deployId":"jcb-mcp"}` starts the same recipe. Use one owner. |
| Complete site ZIP from a previous build | Keep the original file. Open a clean [Playground](https://playground.joomengine.org/?start=0), expand the header and **Upload** that ZIP once. Wait for restoration. Verify the project, existing records and latest edits before extending them. |
| Deployment JSON | In **Deployment → Advanced configuration → Import configuration**, select the supplied file and choose **Use this deployment**. This recreates the recipe. If previous edits are needed, use the Complete site export or original owner. |
| Running Playground or Desktop | Resume the owner window or [attach to it](../testing/playground/agent-connections.md). Preserve its profile, data and pending work. |
| Existing Joomla website | Where the guide advertises it, select `{"environment":"joomla"}`. Use the site's authorised connection or [configure a compatible client](#set-up-the-joomla-side). Check site identity and actual permissions before changing anything. |

In Playground, wait for Joomla and open **Admin**. [Work in the selected project](request-to-extension.md). Run [Init, Pull, Reset or Push](../standards/repository-operations.md) only as requested, preserving configured branches. For Playground builds, [return the updated Complete site ZIP and reopening instructions](delivery.md#preserve-and-restore-a-complete-playground-site) unless a different result was requested.

## Run locally with Docker or Desktop

If a fresh build has no usable browser, try Docker on an authorised host. For a supplied project, retain the original workspace or restore it in another compatible Playground, including Desktop. A fresh container cannot recover prior edits. When the agent cannot reach the machine, give the operator the relevant setup steps and say which capability is missing.

- **Docker.** For a fresh local JCB site, request `{"browserAvailable":false}` from `playground_guide` or the local `workspace_guide`. Follow the returned Bash setup for [Docker Compose](https://github.com/joomengine/docker/blob/master/docker/docker-compose.yml) with `JOOMENGINE_IMAGE=octoleo/joomengine:latest-mcp`. It replaces sample passwords, binds port 8080 to loopback and starts an isolated project. Keep its directory and private `.env`. Existing volumes retain their original installation. Once Joomla is ready, in the printed directory run `docker compose exec -T --user www-data joomla php cli/joomla.php joomla:mcp:jcb-sync`, then the same command ending in `joomla:mcp:self-test`. For stdio, have a trusted local client run `docker compose exec -T --user www-data joomla php cli/joomla.php joomla:mcp:serve` there. Discover and test a read before writing.
- **Desktop.** On the agent's or user's authorised computer, choose a [release](https://github.com/joomengine/joomengine/releases/latest) for Windows, macOS or Linux and verify its checksum. For Arch, Fedora RPM and Debian packages, check [VDM availability](https://get.vastdevelopmentmethod.com/joomengine/-/packages) and [verify the feed signing key](https://github.com/joomengine/joomengine/blob/main/docs/install-vdm.md). Desktop loads the hosted Playground. Open the intended site with internet access. To attach an agent, wait for **Saved locally**, quit, and [relaunch the same profile with loopback debugging](https://github.com/joomengine/mcp/blob/main/docs/attach.md#joomengine-desktop). Set `JOOMENGINE_BROWSER_ENDPOINT=http://127.0.0.1:9222` for the local `@joomengine/mcp` process. Call `workspace_list`, `workspace_attach` with the chosen `tabId`, then `workspace_info`. Detach with `workspace_close` and restart Desktop normally to close the listener.

<!-- joomengine:joomla-start -->

## Set up the Joomla side

Use the existing site only for the requested work. General Joomla tasks can use the site's available features without JCB. Reuse the working connection and its stored credentials. For a new connection, choose the native server for direct HTTP or its Composer bridge. The independent [Node server](https://www.npmjs.com/package/@joomengine/joomla-mcp) uses Joomla Web Services directly. For Node, configure Joomla's token plugins, API access and resource permissions below, skipping native MCP installation and native-only settings.

1. For the [native package](https://github.com/joomengine/mcp_package), check the [current requirements](https://github.com/joomengine/mcp_component/blob/main/docs/GETTING-STARTED.md). The inspected version supports Joomla 6.1–6.x with PHP 8.3+ and curl, fileinfo, json, mbstring and sodium. Select the latest compatible stable ZIP from the [MCP update feed](https://raw.githubusercontent.com/joomengine/mcp_package/main/.github/joomengine_mcp_update_server.xml), verify its SHA-512 and install via **System → Install → Extensions → Upload Package File**. Open **Components → JoomEngine MCP**.
2. Check **Web Services - JoomEngine MCP**, **Console - JoomEngine MCP**, **API Authentication - Web Services Joomla Token**, and **User - Joomla API Token**. Updates can preserve a previously disabled state. Enable the native resource plugins the application needs.
3. In **JoomEngine MCP → Options**, set **Canonical Joomla API URL** to this installation's trusted HTTPS URL ending in `/api/index.php`, including any installation subdirectory. Record the **Site alias**. The client and Joomla's own API forwarding must reach this host.
4. Use a dedicated authorised API identity. Check `core.login.api`, `mcp.access`, `mcp.execute`, viewing access levels, provider/definition publication and the target component's ACL. Writes additionally require the relevant `mcp.write`, resource and approval permissions. A server grant never expands Joomla ACL.
5. Include the account's group in **User - Joomla API Token → Allowed User Groups**. Have the user sign in to their own profile, enable **Joomla API Token → Active**, save, and enter the token directly into the client's secure credential field or host secret store. If no secure input exists, have the operator configure the client locally. Keep tokens out of chat, command arguments, URLs, project files and receipts.

## Connect and discover actual capabilities

Select a transport supported by the [agent host](https://github.com/joomengine/mcp_component/blob/main/docs/CLIENT-CONNECTIONS.md).

If the local Playground MCP has `JOOMENGINE_COMPOSER_SITE` and `JOOMENGINE_MCP_COMPOSER_BIN` set for a [configured Composer alias](https://github.com/joomengine/mcp/blob/6c290b82c03eaf1bcea2b4a1e8408544ddc2a16d/docs/joomla.md#reach-a-separate-native-joomla-site-over-composer-stdio), verify `provider_info({"provider":"composer"})` and use `composer_tools` and `composer_call` for that site. Its `native_tools` and `joomla_tools` operate on the selected browser site. Keep the two targets distinct.

| Connection | Address/configuration | Boundary |
| --- | --- | --- |
| [Composer bridge](https://packagist.org/packages/joomengine/mcp-client) | On the workstation run `composer require 'joomengine/mcp-client:^1.0'` and `composer check-platform-reqs`. Launch `./vendor/bin/joomengine-mcp connect` over stdio with `JOOMENGINE_MCP_URL` set to the HTTPS Joomla base including any subdirectory, and `JOOMENGINE_MCP_TOKEN` from the secret store. | Requires the native server and a client able to start local processes. The bridge appends the endpoint path. |
| Direct Streamable HTTP | Installation base URL plus `/api/index.php/v1/joomengine-mcp`. Configure the client's secure `X-Joomla-Token` or Bearer authentication. | Requires the native server and support for its authentication. A session ID is not authentication. |
| [Node stdio](https://github.com/joomengine/joomla-mcp#connect-your-first-joomla-site) | On Node 22.12+ run `npm install --prefix . @joomengine/joomla-mcp` in a private project. Copy `node_modules/@joomengine/joomla-mcp/config/sites.single-site-readonly.example.json` to `sites.json`. Set `sites.company.api.baseUrl` to the HTTPS Joomla base and keep `tokenEnv` as `JOOMLA_COMPANY_TOKEN`. | Launch `node_modules/.bin/joomla-mcp` with `JOOMLA_MCP_CONFIG` set to the absolute configuration path and `JOOMLA_COMPANY_TOKEN` injected privately. Restrict `sites.company.toolsets` to discovery and the required reads, including `extensions.read` for inventory. |
| Remote-only host needing OAuth | Use a separately hosted compatible adapter with the Joomla token upstream. | The PHP client supplies neither a hosted listener nor an OAuth adapter. |
| Trusted local server console | Run `php cli/joomla.php joomla:mcp:self-test` and launch `php cli/joomla.php joomla:mcp:serve` from the Joomla root. | Uses the native console plugin and local server authority. |

After connecting, complete MCP initialisation through the client and paginate `tools/list` using `nextCursor`. Inspect the returned schemas instead of constructing tool names from database tables. With the seeded catalogue, the useful starting reads are `joomla_sites_list` and `joomla_capabilities` with `{}`, followed by `joomla_actions_search` and `joomla_action_describe` for the intended task. Use the server's discovered site alias, not a different local client nickname.

Execute a small authorised read and verify the target. Check entity reads and writes, acquisition, compiler jobs and artifact access separately. Search with `includeWrites: true` where supported when looking for authorised writes.

## Add JCB to an existing Joomla site

1. When JCB work is requested, check installed extensions with `joomla_extensions_list` where available or in Joomla Administrator. Reuse a compatible installation. Before an authorised install, check the target version and confirm there is a recovery path. Select the latest compatible stable `pkg_component_builder` from the [JCB update feed](https://raw.githubusercontent.com/joomengine/Joomla-Component-Builder/refs/heads/6.x/componentbuilder_update_server.xml) for Joomla 6. Use that entry's `downloadurl` for the [tagged ZIP](https://github.com/joomengine/pkg-component-builder/tags) and verify `sha512`. Respect the [version policy](../standards/version-policy.md) for other targets.
2. Describe and use a genuine authorised installer if the connected site offers one. The inspected native and Node catalogues gate `extension:install`. A CLI inventory entry, an enable/disable tool or Playground's `extension_install` gives no installation authority on another site. Use **System → Install → Extensions → Upload Package File** in the target administrator, or, with authorised server shell access, set `verifiedZip` to the verified archive's absolute path and run `php cli/joomla.php extension:install --path="$verifiedZip"` from that Joomla root. If no authorised installer is available, give the administrator the verified package and these steps.
3. Verify the installed `com_componentbuilder` version and enable **ComponentBuilderApiRoutes** (webservices) and **ComponentBuilderCommands** (console) for the requested capabilities. On the native server choose **JoomEngine MCP → Operations → Refresh JCB definitions** or run `php cli/joomla.php joomla:mcp:jcb-sync` from the Joomla root. Native background jobs also need compatible PHP CLI, process launch permissions, `proc_open`, `pcntl_fork`, `posix_setsid` and writable private artifact storage.
4. For [Node JCB operations](https://github.com/joomengine/joomla-mcp/blob/main/docs/JCB.md), use `discovery` and `jcb.read` for API reads. Add `jcb.write` for authorised mutations or `jcb.execute` for compiler/package jobs. Both need a private approval secret configured by `approval.secretEnv`. Jobs require the matching PHP companion, a local Joomla root, an authorised actor and a private job directory on the Joomla host.
5. Rediscover actions and confirm a small JCB read. If the required schema, grant or job support is missing, use the same site's supported JCB administrator workflow where authorised. Report exactly which step remains unavailable.

<!-- joomengine:joomla-end -->

## Author, acquire and compile

1. Resolve reusable sources and build the application graph using the [reuse procedure](../standards/entity-reuse.md) and model-specific contracts. Read existing records before creating duplicates. Preserve GUIDs and relationships across repository and MCP representations; local numeric record IDs are not portable GUID replacements.
2. Describe each selected action. Use its exact input schema, filters, nested form/subform representation and identity aliases. Inspect whether code fields are decoded text or require a documented transform. Never guess a generic CRUD endpoint or insert straight into JCB tables to bypass a missing model operation.
3. For writes, follow the server's returned grant/plan/apply protocol. At this baseline: inspect `joomla_permissions_list`; request a missing scope with `joomla_permission_request`; have the operator supply the exact required acknowledgement before `joomla_permission_approve`; prepare the write with `joomla_action_write_plan`; inspect effects and apply its valid `confirmationToken` with `joomla_write_apply` after the required confirmation. An AI host's approval dialog does not replace a server challenge. Reuse valid task-authorised grants; do not introduce additional blanket approval pauses.
4. A `dryRun: true` plan is a non-mutating preview and supplies no apply token. Keep the same operation's UUID idempotency key and execution evidence. After a lost response, inspect the operation before retrying; a newly invented key can duplicate an already-completed write.
5. Save/read back the fields, views, linking records and custom code. Package `get`, Init, Pull, Reset and Push can change state; select them from their actual discovered contracts and the [package operation scope](../packages/workflows/README.md#operation-scopes-that-govern-these-workflows), not their names alone. Run the requested operations in the named areas and order, preserving identities and configured write branches. Otherwise continue with the existing records.
6. Request the supported compiler operation for the actual component and target. A returned job is an acceptance receipt, not completion. Poll `joomla_job_status` for that `jobId`; inspect errors and terminal state. Use `joomla_job_artifacts` and bounded `joomla_job_artifact_read` chunks where available; verify assembled size and SHA-256 against server metadata.
7. Install and exercise the generated consumer using the authorised available interface. Test CRUD, relationships, custom PHP behaviour, API permissions and relevant failure cases. Carry diagnostic fixes back to JCB records or repository definitions, then compile and test again. Finish using [delivery and portability](delivery.md).

This protocol is source-backed guidance, not a claim that every resource on every installed JCB version passes it. The native integration ledger includes version-specific unavailable operations, including legacy language-translation source creation. Report a concrete missing capability and use another supported authoring interface when possible.

## Use MCP with Playground

Choose **JCB + MCP** when the selected deployment/runtime supports it. The inspected Playground supplies an authenticated **same-browser** HTTP client for the installed native package. Its explicitly created Playground API handle exposes `getMcpConnection()`; `src/mcp.mjs` exports `createMcpClient()`. An authorised integration harness can use that handle's request transport and private token, initialise the client, discover tools, and close the session. Follow the browser tool's permitted APIs: the shipped UI does not promise a public `window.playground` handle.

**Current capability gate:** Playground `df82e34a`, inspected 2026-11-09, supports nested same-site HTTP through disposable CGI workers. Its upstream `test/mcp-http.mjs` asserts authenticated initialisation, discovery, action description and a real `content.categories.list` API read, including returned category data, MCP ping and subsequent frontend health. This supersedes the earlier `58b21b3` restriction on recursive API requests. It is a source/test-contract finding; this documentation review did not execute that browser test or certify every JCB write/compiler action.

Discover and describe the needed action, execute an authorised read first, and verify the saved state for each write. Native CLI worker jobs and stdio remain outside this browser integration. For an unavailable operation, continue through the same site's supported GUI. Do not infer full component authoring support merely from successful category listing, or reject a current action solely because the older worker implementation could not execute it.

Use the [local Playground MCP](../testing/playground/agent-connections.md) or [JCB administrator](../testing/playground/README.md) in the selected workspace to author, compile and test.

## Failure recovery and acceptance

- On 401/403, inspect identity, token, canonical host, origin, ACL and definition visibility; do not weaken site permissions to force a pass.
- On missing tools, inspect actual extension/plugin installation and refresh definitions. Missing API or CLI routes are not created by a registry entry in this skill distribution.
- On uncertain or long-running writes, inspect the owned operation/job and read the resulting state. Cancellation can leave partial effects. Reconciliation records inspected reality; it is not an undo or replay.
- If a client transport or browser route is unavailable, name the exact missing capability and continue independent source work or a supported GUI route. Ask only for the connection, permission decision or business information actually needed.

Retain a sanitised receipt: site identity, installed Joomla/JCB/MCP versions, discovered action/schema, source and destination revisions, affected GUIDs, grant/plan/job outcome without secret tokens, saved-value verification, artifact hashes and application checks. Report connection/discovery, authoring, compilation, installation and runtime separately. A tool listing is not evidence of a completed component.

## Source evidence

Workspace and installation sources inspected 2026-12-14. Check the installed revision and current release channel before acting.

| Source | Evidence |
| --- | --- |
| MCP v0.2.1 [public tools](https://github.com/joomengine/mcp/blob/6c290b82c03eaf1bcea2b4a1e8408544ddc2a16d/worker/src/server.ts), [workspace choices](https://github.com/joomengine/mcp/blob/6c290b82c03eaf1bcea2b4a1e8408544ddc2a16d/src/workspace-guide.ts), [Compose master](https://github.com/joomengine/docker/blob/e430d1b97e6d433693450fbad9570984bf6fe457/docker/docker-compose.yml) | `createGuideServer` exposes public guidance. `workspaceGuide` supplies the browser steps and private Compose setup for the `joomla` service. |
| Desktop [v0.2.1 packages](https://github.com/joomengine/joomengine/blob/64637b69c11b43201dfdf5a69adebccd6b51ce65/docs/README.md), [main feeds](https://github.com/joomengine/joomengine/blob/c7c618d41b4483cd6ff4110fde56250dc6f0e289/docs/install-vdm.md), [MCP v0.2.1 attachment](https://github.com/joomengine/mcp/blob/6c290b82c03eaf1bcea2b4a1e8408544ddc2a16d/docs/attach.md#joomengine-desktop) | Release formats, feed keys and local Qt/WebView2 listeners. |
| Native MCP v1.0.12 [setup](https://github.com/joomengine/mcp_component/blob/9365dee04c1ee2df4efe80082b862fd2d5619eda/docs/GETTING-STARTED.md), [transports](https://github.com/joomengine/mcp_component/blob/9365dee04c1ee2df4efe80082b862fd2d5619eda/docs/CLIENT-CONNECTIONS.md), [Composer main](https://github.com/joomengine/mcp_client/blob/14aaa47ac7552abc4b0a89f4d0df8c14d29d5c15/README.md) | Joomla prerequisites, token and ACL setup, direct HTTP, `connect`, refresh and background jobs. |
| Node main [site configuration](https://github.com/joomengine/joomla-mcp/blob/06782258687cb476d7d1f8e9449afd133d226ab3/README.md), [JCB](https://github.com/joomengine/joomla-mcp/blob/06782258687cb476d7d1f8e9449afd133d226ab3/docs/JCB.md) | API toolsets, approval secret, on-host companion and compiler requirements. |
| [MCP main feed](https://github.com/joomengine/mcp_package/blob/bfeddc02fef40d91a7ccba9801a2ee7e1256b23b/.github/joomengine_mcp_update_server.xml), [JCB 6.x feed](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/componentbuilder_update_server.xml), [JCB v6.2.1 package](https://github.com/joomengine/pkg-component-builder/blob/1aa00148cf4726a6eb0754d56250ea2411bc9951/pkg_component_builder.xml) | Stable package selection, ZIP URLs, SHA-512 checksums and bundled JCB plugins. |
| [Native v1.0.12](https://github.com/joomengine/mcp_component/blob/9365dee04c1ee2df4efe80082b862fd2d5619eda/admin/data/catalogue-seed.json#L32236-L32242), [Node main](https://github.com/joomengine/joomla-mcp/blob/06782258687cb476d7d1f8e9449afd133d226ab3/src/catalog/cli-command-targets.ts#L53), [Joomla 6.2.2](https://github.com/joomla/joomla-cms/blob/c4e28fad1c78313343759b8af2d656706f8ed026/libraries/src/Console/ExtensionInstallCommand.php) | Both MCP catalogues gate `extension:install`. Joomla's `ExtensionInstallCommand` accepts a local path through its own CLI. |

Earlier evidence from 2026-11-03 and the subsequent Playground update follows.

| Source | Evidence |
| --- | --- |
| [Native setup](https://github.com/joomengine/mcp_component/blob/f1375656ea4f1f62955253a6b5daa0979e9c6cb5/docs/GETTING-STARTED.md) | Package/plugin setup, ACL, token, canonical API URL, grant/plan/apply flow, JCB refresh, worker prerequisites and artifacts. |
| [Native client connections](https://github.com/joomengine/mcp_component/blob/f1375656ea4f1f62955253a6b5daa0979e9c6cb5/docs/CLIENT-CONNECTIONS.md) | PHP/stdin bridge, direct HTTP, host authentication compatibility and absent hosted OAuth adapter. |
| [JCB integration contract](https://github.com/joomengine/mcp_component/blob/f1375656ea4f1f62955253a6b5daa0979e9c6cb5/docs/integrations/JCB.md) | Installed route/command discovery, generated API maintenance source and version-specific acceptance gaps. |
| [Playground MCP release](https://github.com/joomengine/mcp/releases/tag/v0.1.0), [Joomla provider](https://github.com/joomengine/mcp/blob/v0.1.0/docs/joomla.md), [end-to-end checks](https://github.com/joomengine/mcp/actions/runs/45385740434) | The published Node package operates browser-owned Joomla and JCB, attaches to client workspaces, and integrates the TypeScript, site-native and Composer providers. |
| [Playground MCP integration](https://github.com/joomengine/playground/blob/df82e34a104019c34bcbfd251d37bd9d88d347a0/dependencies/mcp/README.md), [client](https://github.com/joomengine/playground/blob/df82e34a104019c34bcbfd251d37bd9d88d347a0/src/mcp.mjs), [test](https://github.com/joomengine/playground/blob/df82e34a104019c34bcbfd251d37bd9d88d347a0/test/mcp-http.mjs), [network contract](https://github.com/joomengine/playground/blob/df82e34a104019c34bcbfd251d37bd9d88d347a0/docs/network.md) | Refreshed 2026-11-09: same-browser transport, nested API category-read test contract, per-action verification and external reachability boundary. |
