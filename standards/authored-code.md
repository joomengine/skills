# Maintain readable JCB source

**Authority: project policy.** An agent's deliverable includes maintainable blueprint and Power source as well as a working extension. Apply this standard to GUI PHP fields, custom code, Powers, Templates, Layouts, JavaScript, CSS and compiler plugins. Preserve the established style of reused implementations and their licences.

## Keep implementation inside JCB

When asked to build with JCB, keep implementation within **JCB's native authoring and compilation architecture**. Do not introduce independently maintained application code, plugins, modules or override packages that bypass this architecture unless the user explicitly authorizes that departure. Putting hand-maintained files inside a generated extension's directory does not make them JCB-authored source.

**New builds start as JCB definitions, not as independently coded Joomla extensions.** Do not hand-code a new component, form scaffold or SQL schema outside JCB and then use Extrusion to pull it back in as a shortcut. Ending inside JCB does not make that outside-first workflow native. Extrusion remains appropriate for migrating genuinely pre-existing source/schema supplied or discovered for the task; record that provenance before using it.

Author new Fields, views, Powers and relationships through JCB in Playground, or through an authorized native definition repository/MCP route followed by JCB import, compilation and Playground validation. Editing a serialized JCB definition is not the same as hand-coding generated Joomla output.

Before adding an editor or writer, apply [component architecture](../packages/workflows/component-architecture.md). Keep ordinary editing in the owning Admin View. A specialised operation may use a shared Power to change many records within its declared scope. Moving duplicate ordinary editing into a Power, plugin, JavaScript or AJAX still bypasses the owner.

Use Fields, Admin Views, Dynamic Gets, Site/Custom Admin Views, Templates, Layouts, supported hooks and Custom Code for their intended responsibilities. Super Powers, JCB-authored plugins/modules, supported compiler plugins and configured libraries/files/assets remain legitimate parts of the architecture when their maintained source and dependencies participate in the reproducible build. Custom PHP and external library dependencies are not themselves a departure; a parallel implementation maintained outside that build is.

Prefer this native path and explain its benefits when a separate implementation is proposed:

- One maintained authoring graph lets subsequent compilation reproduce the application rather than overwrite or omit hand patches.
- Reusable records and Powers preserve identities and declared relationships, reducing duplicated behavior and divergent fixes.
- JCB handles its supported Joomla generation, class references, packaging and language collection together; independent packages require their own compatibility and delivery work.
- Exportable definitions and retained dependencies make review, handover and rebuilding easier. Tests still establish whether the resulting extension actually works.

Proceed with ordinary native design and implementation choices within the authorized task; do not turn this rule into a routine stop-and-ask step. A missing exported blueprint or an untested adaptation calls for source inspection, native reconstruction and validation, not an automatic bypass. The separately maintained [Joomla site shell](../workflows/joomla-site-shell.md) is native to Joomla, not a departure from JCB component authoring. If a genuine requirement cannot be met natively, describe the gap, the best native alternative and the separate maintenance/build burden. Recommend staying native where feasible, and obtain explicit authorization for the specific departure before implementing it. Keep any authorized exception visible in source ownership, build instructions and delivery evidence.

## Keep generated behavior at its native source

**Required for every build, refactor and upgrade.** When JCB or Joomla already owns an outcome, change the owning definition or supported configuration and regenerate. Do not add installer preflight/postflight PHP, update scripts, runtime events, direct database writes, or patches to generated files to recreate or rearrange that outcome. A hook stored in JCB is still a workaround if it modifies what another JCB record already defines. Keep one maintained source for the behavior. The [standard component installer checks](../packages/workflows/extension-upgrade.md) apply the maintained configuration and schema on install and update. Include them from the first build.

| Requested outcome | Maintained source |
| --- | --- |
| Administrator menu entry, order or dashboard shortcut | [Component view associations and menu/dashboard settings](../packages/models/component.md#configure-modern-administrator-navigation). |
| Different component defaults for a particular frontend menu item | [Component configuration and native menu parameters](../packages/workflows/admin-authoring-patterns.md#2-component-defaults-with-menu-specific-overrides). Set the override where Joomla reads it, not in an installer or view hook. |
| Initial records in a fresh installation | The affected Admin View's native MySQL install configuration. Choose **Table** and its source map when compiling from a populated source site; the installer consumes the generated SQL rather than a second PHP seeder. |
| Custom SQL required on each fresh installation | [Joomla Component → MySQL → Install](../packages/workflows/extension-upgrade.md#choose-where-sql-belongs). Keep routine schema changes out of Update Dump. |
| Configure the update site | Set the [XML feed and release ZIP URL](../packages/workflows/extension-upgrade.md#configure-and-verify-the-release-endpoints) through JCB. Never change Joomla update-site records through installer SQL or PHP. |
| An existing site's schema or stored data must legitimately change on upgrade | Follow the [extension upgrade workflow](../packages/workflows/extension-upgrade.md). Use the supported schema/update mechanism, with explicit migration code only for a real transition that the standard path cannot express. Preserve administrator choices and unrelated state. |

Before adding lifecycle code beyond the standard checks, identify the exact install, update or uninstall obligation and why the native settings or generated output cannot express it. A legitimate versioned data migration is different from forcing the same presentation or configuration on every update. If a supported setting emits the wrong output, confirm the target and trace the owning compiler path; fix the source within the authorized scope or report the gap. Do not introduce a silent second owner. Existing workaround code made redundant by the native fix must be removed from its editable JCB source.

**Acceptance:** identify the owning record and field; inspect the compiled artifact before it is installed; verify the actual consumer on the supported target. For upgrade changes, also check an earlier installed version with representative existing settings/data. A successful install is not a pass if it depended on a corrective hook that the native definition made unnecessary.

## Choose the native owner before writing code

**Keep the site shell in Joomla.** A Joomla site template owns the page wrapper, site-wide theme, header/footer and module positions. Joomla menus and module assignments configure them. JCB Site Views, Templates and Layouts own the component output inside that wrapper, including its Bootstrap structure and scoped feature assets. Follow the [site-shell workflow](../workflows/joomla-site-shell.md) before designing a new frontend.

Start from the [native feature decisions](../packages/workflows/component-architecture.md#native-feature-decisions), [reference implementations](../examples/reference-patterns.md) and [entity reuse procedure](entity-reuse.md). Use the [implementation choice](../packages/workflows/component-architecture.md#choose-the-implementation-before-writing-php) to determine whether the duty actually calls for a custom body. Inspect and acquire the feature's linked records and dependencies, then adapt the relevant implementation. Reuse is more than copying one visible PHP fragment: its fields, views, queries, assets, Powers and callers make it work together.

Use [Dynamic Get](../packages/workflows/dynamic-get.md) to define the site data shape and supported query behaviour before adding handwritten queries. Keep view markup in readable Templates and reusable Layouts with explicit input data. Put application algorithms in cohesive [Super Powers](../super-powers/workflows/customize-extension.md) and connect them through the appropriate lifecycle fields. A small supported operation does not need an extra adapter, service container, staging layer or compiler plugin merely to look complete. Extend the existing implementation where the actual application contract requires more behaviour.

Before writing a custom body, name the behavior, owning JCB record/field, and generated method or file. Inspect a matching public reference and verify the scope on the target build. Use the [Hello World field map and Service Directory worked trace](../examples/reference-patterns.md#native-code-placement-and-composition) and the [presentation hook map](../packages/models/presentation-and-queries.md). In particular:

- **Dynamic Get / model:** use native selection, joins, restrictions and related getters. Use the matching model hook to normalize stored values and prepare results. Resolve settings that affect data or business behavior upstream, with explicit component, menu and item precedence as applicable. Keep reads, writes and normalization out of display hooks and templates. A model returns data or a domain outcome; request handling and redirects belong to the caller.
- **Controller:** accept and validate request input, delegate work, and choose the response or redirect. Do not repeat queries, normalization or business rules in each action. If multiple tasks need the same behavior, delegate to one maintained implementation without breaking callers that still rely on existing task names.
- **HtmlView:** call the model, pass prepared values to presentation, and handle document, toolbar and view lifecycle work. Reuse the initialized application, document and other objects in the verified scope. In a PHP Document hook, prefer the view's document and acquire the manager once for the authored block if no initialized local is available. Do not fetch the application again just to reach the same document.
- **Template / Layout:** render explicit inputs. Reading a prepared display flag, choosing a branch, formatting a label or grouping prepared cards for display is legitimate. Do not fetch global settings again, decode or mutate stored records, or reconstruct application policy here. Keep simple preamble statements in the native Custom View Script and use distinct template/layout input contracts.

Use the [native coding recipes](../examples/native-code-recipes.md) for exact field-to-output steps when implementing a component option, translating and rendering text, loading assets or wiring a Power.

If a feature seems difficult, first check the data shape, stage of the request and code slot. Move the logic to its native owner or reuse the existing helper before adding another service, override or compiler plugin. Do not cancel or escalate an ordinary design choice that has a native solution.

## One responsibility, one implementation, one point of maintenance

**Mandatory project policy.** Maintain behaviour in one authoritative implementation and call it from every consumer that needs the same contract. This is as important for a small string operation as for an entire data service. A change to the shared implementation should require changing its maintained source once, then rebuilding affected consumers with the updated dependency, not editing thousands of individual call sites.

Before authoring a PHP field, method, template or Power:

1. Identify the operation and the value, context, safety rules and result it must provide. Look for an existing native JCB feature, generated helper, Joomla API or shared Super Power with that contract. Follow [reuse and dependency resolution](../super-powers/reuse-and-dependencies.md); inspect its actual implementation and caller, not just a similar name.
2. Call the existing implementation directly when it is stateless; otherwise compose with the existing service through its established constructor, provider or Factory. Reuse the supplied view/model/application objects when they already own the required state. Keep the dependency's identity and use the supported JPK/SPK or established alias.
3. Only when the native capability does not supply the actual requirement, extend the relevant component-owned service at its existing responsibility boundary, or author a small cohesive Power for genuinely new shared behaviour. Give it one maintained implementation and explicit callers. Do not create a local wrapper, copy a Power body under another GUID, or add a new Factory simply to reproduce an existing contract. Do not modify shared upstream code or other projects without authorization.
4. For existing code in the task's scope, consolidate equivalent implementations into the existing owner; remove the superseded code, unused imports and registrations after checking their callers. Retain intentionally different contracts, for example separate output encoding for HTML, JSON and JavaScript. Repeated calls to a single helper are good reuse; repeated implementations of its algorithm are not.

### Reuse the actual native building blocks

| Responsibility | Native owner to reuse | What the authored consumer does |
| --- | --- | --- |
| Strip markup and safely render plain text | [StringHelper Power](https://github.com/joomengine/super-powers/blob/9cd980492bed4c8177a6e32b703641950ec93604/src/1f28cb53-60d9-4db1-b517-3c7dc6b429ef/code.power#L255-L298), exposed by generated HtmlView `sanitize()` | Render using [the native output helper](#use-native-helpers-for-frontend-output). Keep the text algorithm, charset and encoding policy in StringHelper. |
| Test a non-empty, non-whitespace string | [StringHelper::check()](https://github.com/joomengine/super-powers/blob/9cd980492bed4c8177a6e32b703641950ec93604/src/1f28cb53-60d9-4db1-b517-3c7dc6b429ef/code.power#L10-L20) | Call the same predicate where its string-only contract fits; the Field's mandatory validation and domain rules retain their own owners. |
| Provide a component entity's immutable GUID | [Native GUID Custom Code hooks](../packages/workflows/application-identities.md#wire-the-native-guid-hooks) | Apply the same shared form/save implementation to the owning Admin Views. |
| Read and reconcile related child rows | [JCB Data.Subform](../packages/workflows/normalized-subforms.md) | Connect the expert Field's get/save hooks to the shared service with the actual child table, identity and parent-link information. Keep caller-specific ownership rules in the owning feature. |
| Create/edit real Joomla accounts in a parent editor | [Demo Data.UsersSubform](../packages/workflows/user-creation-subform.md) | Reuse the native Expert field hooks, User Entity Map and group configuration. Enforce account/group permissions in the owning save operation; Joomla handles the account. |

These are real reusable mechanisms, not a compulsory dependency on every helper for every component. Apply the same decision to other operations: find the established owner, consume its contract, and centralize genuinely new shared behaviour without creating unnecessary layers.

## Write source another developer can maintain

For data-oriented PHP, start with the [shipped JCB Data class reference](../super-powers/workflows/read-jcb-data.md). Inspect what the chosen method does and why it owns that work before adding a class, method or persistence path.

For a new cross-layer feature, map each business rule to one owner before authoring. Use the [worked service example](../super-powers/workflows/design-a-service.md) to name the JCB hook, service contract, dependency construction, and expected outcome. Keep a constructor focused on its typed dependencies; use the owning provider for shared service construction and keep operation-specific state in the operation. Review the first native caller and its failure path before repeating the pattern across the component.

- Use tabs for indentation and the established brace style. In authored PHP methods and control blocks, put opening braces on their own lines. Preserve a reused template's consistent PHP alternative syntax where it makes HTML easier to read.
- Keep one statement per line. Space operators and arguments, separate logical steps with blank lines and wrap long calls, arrays, conditions and HTML attributes. Do not compress a maintained method, template or script into dense lines.
- Give methods one coherent responsibility and use descriptive names. Document classes, properties and all authored methods, including protected/private methods, using the [Joomla-style PHPDoc contract](#document-php-contracts-in-joomla-style). Comments should explain lifecycle assumptions, decisions or constraints, not narrate every statement.
- Indent HTML according to its structure. Split distinct view sections into Templates and shared display fragments into Layouts where this makes ownership and reuse clearer. Render data already prepared by the model; keep persistence, import orchestration and session mutations out of presentation markup.
- Keep scripts and styles in their supported JCB asset/code locations. Generated or deliberately minified delivery assets are separate from the readable source maintained in JCB.
- Respect the receiving field's contract: body-only PHP, class members, full HTML or another expected form. Preserve JCB placeholders and custom-code references rather than replacing them with one build's resolved values.

If the receiving context is unclear, [trace a GUI code field](../packages/workflows/debug.md#trace-a-gui-code-field) with a temporary comment and inspect JoomEngine Code before adding boilerplate or changing a method's structure.

For presentation preparation, follow [Custom View Script placement](../packages/models/presentation-and-queries.md#put-preparation-php-in-custom-view-script): enable the owning record's script, enter raw PHP without opening/closing tags, and keep readable markup in the presentation body. Preserve the actual Template/Layout input scope.

## Fix defects at their source

**Required:** repair the owning implementation. Reproduce the smallest failing case and trace it to the source before changing code. Start with the native owner: the Joomla template/configuration for shell problems, JCB records and assets for authored output, the shared Power for shared behavior, or the compiler for a generation defect. If generated PHP is wrong, identify the emitter or the input that produced it; apply the change in the maintained source and regenerate.

1. Put the correction where the behavior already lives. Reuse existing helpers and supported Joomla/JCB lifecycles. A second handler, wrapper, override, retry or fallback must serve a documented requirement of its own; it must not mask an incorrect result from the owner.
2. Remove obsolete workaround code and its unused registrations, imports, assets or dependencies after confirming no caller still needs them. Preserve deliberate compatibility and error handling that remain part of the contract. Keep the change focused on the defect and affected consumers.
3. For custom behavior, prefer cohesive classes, explicit typed dependencies and the [existing Joomla/JCB DI pattern](../super-powers/workflows/design-a-service.md). Reuse the owning provider/container when there is one. Resolve only services the path needs; share reusable services in the correct scope and keep mutable operation state local. Reuse a native hook or existing service for a small change rather than adding another container or eagerly constructing an application-wide object graph. If the fix changes a hot path or adds work, check the affected query count, asset loads or memory use as appropriate.
4. Run the failing case and a neighboring case after recompilation and installation. Verify that the real caller works with the old workaround removed, and report the owner changed, code removed and cases exercised.

**Example: an alphabetic catalogue.** Open the Site View and identify its main list [Dynamic Get](../packages/workflows/dynamic-get.md). Under **Ordering**, add the title column (for example, `a.title` if `a` is the confirmed main-table alias) as the first **Table Key**, with **Ordering Direction** ascending. Use that table's primary key (here `a.id`, ascending) as the second row so duplicate titles have a stable order across pages. The Template loops over the result in the order it receives it. Remove any now-redundant Template sort after checking its other consumers. Recompile, then verify the list and a page boundary with duplicate titles.

## Document PHP contracts in Joomla style

**Project policy:** a one-line label such as “component-specific import definition” is not sufficient documentation of a maintained class or method. Use structured PHPDoc, including for private helpers. Keep it accurate and useful rather than adding decorative text or tags that do not describe the code.

- Classes: explain the responsibility and important lifecycle/dependency assumptions, with an accurate `@since`.
- Properties: explain what the value represents; include `@var` with its type (and array element/shape detail when useful) and `@since`.
- Methods: a concise summary, a blank line, and further explanation when behavior, side effects or constraints need it. Document each parameter with `@param`, the result with `@return` (including `void`), relevant propagated exceptions with `@throws`, and `@since`. Align tag/type/name columns consistently with the surrounding Joomla-style code.
- Use the version in which the member was introduced in the component or maintained Power. Do not copy Joomla's `1.6` or an upstream JCB version into new application code. Preserve truthful history when reusing a member; if its introduction version is unknown, establish it from project history rather than inventing one.
- Keep PHPDoc and native type declarations consistent. Do not add meaningless parameters or return tags to a class description, or claim exceptions that the method catches internally. Body-only GUI hooks do not need an invented method wrapper just to carry a docblock; document the actual maintained method/class at its owning source.

For example, this private method illustrates the required structure inside a Power with an existing injected Table service. The sample `@since 1.0.0` assumes that is this component's real introduction version. This illustrates a method contract, **not a replacement importer helper** or instructions to write a new wrapper:

```php
	/**
	 * Get the authored field metadata for an import table.
	 *
	 * Standard default fields are not added to the result.
	 * This reads metadata, not the table's stored data rows.
	 *
	 * @param   string  $table  The component table name.
	 *
	 * @return  array  Field metadata, or an empty array when unavailable.
	 * @since   1.0.0
	 */
	private function getImportFieldMetadata(string $table): array
	{
		return $this->table->fields($table, false, true) ?? [];
	}
```

For a source example of structured private-method PHPDoc, inspect core [Mapper::getTableField](https://github.com/joomengine/Joomla-Component-Builder/blob/037752c7e6599aa4cec900138dfb61af7ee4ba8f/libraries/vendor_jcb/VDM.Joomla/src/Import/Mapper.php). Match the quality of its contract documentation, not its historical version number. The [import source review](../packages/workflows/import-acceptance.md#review-source-quality-and-field-discovery) applies this standard alongside dynamic metadata reuse.

## Let JCB resolve class references

For additional Joomla classes, use the appropriate **Joomla Power Key (JPK)** and verify its target-version mapping. For custom/reusable Power classes, use the **Super Power Key (SPK)** or the Power's supported GUID dependency selectors. In active PHP, the reference forms are `Joomla___...___Power` and `Super___...___Power`; catalogue display forms with `---` delimiters are not PHP tokens. Resolve actual keys from the installed catalogue; do not invent them.

Inside a Power, `use_selection` can supply a dependency's short class name or alias. Preserve that selected GUID and the consuming reference together. A bare namespace string copied from generated output does not acquire or include a missing Power. Follow the [customization workflow](../super-powers/workflows/customize-extension.md#author-the-class-and-its-dependencies) for selectors, imports, placement and actual callers.

JCB also supplies imports in particular generated contexts. Reuse an already supplied `Text`, `Route`, `LayoutHelper` or `Html` alias when that exact template provides it; do not add redundant tokens or imports. Check the receiving template and generated file rather than assuming every code field has those aliases. **Observed source:** the [Joomla 6 site template](https://github.com/joomengine/Joomla-Component-Builder/blob/037752c7e6599aa4cec900138dfb61af7ee4ba8f/admin/compiler/joomla_6/default_site_template.php) and [custom admin template](https://github.com/joomengine/Joomla-Component-Builder/blob/037752c7e6599aa4cec900138dfb61af7ee4ba8f/admin/compiler/joomla_6/default_custom_admin_template.php) provide these imports, inspected on 9 November 2026. This is evidence for those contexts, not a blanket import guarantee or required JCB version.

**Required: resolve once, reuse the alias.** For each generated PHP file, use the existing class alias for all calls when JCB or an explicit supported dependency selection already supplies it. Otherwise introduce the required JPK (or SPK, where applicable) once in that file's maintained source, preferably on the first real use. A verified PHP comment-only token can also establish the dependency without an extra call. Use the confirmed short class name for subsequent calls, type references and other ordinary usage in that same file. Repeated tokens are not a coding standard: they obscure calls without adding another dependency. For example, once the Text JPK resolves to `Text`, write the remaining translations as `Text::_()`; follow the [complete language example](../packages/workflows/language-strings.md#1-author-the-source-text-in-jcb).

Dependency resolution is per generated file, not per component or per page. Separately generated Templates, Layouts, classes and reusable Custom Code consumers each need their own supplied import or token. Before consolidating tokens across code fields or removing one from a shared Custom Code fragment, trace every file into which those bodies may be emitted. If a name collides, use the actual verified unambiguous alias; keep the resolving token where a stable alias cannot otherwise be established. Never remove the sole dependency reference or presume that a use statement in the caller is inherited by an included file.

Review authoring dependencies and generated imports separately. Resolved namespaces and ordinary PHP `use` statements are expected in compiled output. The question is whether maintained JCB source declares the right dependencies and the compiler includes, resolves and loads them in the intended client.

## Make user-facing text translatable

**Project policy:** wrap every authored user-facing language string in Joomla's `Text::_()` (using the Text Joomla Power reference once where the generated file needs that import), including headings, button labels, prompts, validation messages and accessible labels. Apply this in Site Views, Templates, Layouts, Custom Code and other JCB code areas; do not leave hard-coded interface text merely because it is inside HTML. Keep HTML outside the translated text and respect the receiving PHP/HTML context. Verify the Text import in each generated PHP file, using its JPK where needed. Compilation should collect the source text and generate the language key and entry; manually inventing `COM_...` keys is not the default authoring workflow.

Follow [Language strings and multilingual components](../packages/workflows/language-strings.md) for PHP/HTML examples, comment-only JPK references, quote-sensitive extraction and every stage of the filtered spreadsheet round trip.

## Use native helpers for frontend output

**Required:** for authored frontend plain-text output, use the generated HtmlView's `$this->sanitize()` wherever the real consumer provides it. In a standalone Layout or another scope without that view method, use the shared JCB `StringHelper::sanitize()` through its verified Power/import (or a deliberately supplied equivalent native helper when the actual output contract requires it). This includes visible text, translated labels and values in quoted HTML attributes whose intended result is plain text. Use the unshortened form (default or explicit `false`) for attributes and other exact unshortened display values. Verify the consuming scope, alias, version and value type.

The use of direct `htmlspecialchars()` in an authored rendering call site is prohibited when the native sanitizer safely expresses the output contract. The encoding primitive belongs inside the owning helper, not repeated throughout views, Templates, Layouts or Custom Code. An exception is allowed only for genuinely different output requirements for which the native helper is unsuitable; record the reason at the owning source and use the appropriate context-specific safe mechanism. The [StringHelper Power definition](https://github.com/joomengine/super-powers/blob/9cd980492bed4c8177a6e32b703641950ec93604/src/1f28cb53-60d9-4db1-b517-3c7dc6b429ef/settings.json) is the authoritative reusable identity (`1f28cb53-60d9-4db1-b517-3c7dc6b429ef`). The [Joomla 6 generated HtmlView method](https://github.com/joomengine/Joomla-Component-Builder/blob/dac8ea21d6969e706863026d3decd5a2746127c4/admin/compiler/joomla_6/SITE_VIEW_HTML.php#L220-L238) delegates directly to that Power. It returns non-string input unchanged, so supply a string where the markup expects one.

For a view-owned Template rendering a prepared endpoint string as plain text, for example:

```php
<span><?php echo $this->sanitize($endpoint, false); ?></span>
```

The maintained view code does not need its own encoding implementation. If the value is used as a navigable URL or another special context, apply the corresponding validation and encoding requirements in addition to using the correct output helper.

For a standalone Layout with a plain-text `label` input, this is a small authored markup example. The Power key is the one used by the inspected [Joomla 6 HtmlView template](https://github.com/joomengine/Joomla-Component-Builder/blob/037752c7e6599aa4cec900138dfb61af7ee4ba8f/admin/compiler/joomla_6/SITE_VIEW_HTML.php#L184-L202); verify its resolution in the installed catalogue and compiled Layout.

```php
<span><?php echo Super___1f28cb53_60d9_4db1_b517_3c7dc6b429ef___Power::sanitize((string) ($displayData['label'] ?? '')); ?></span>
```

For plain text in markup or a quoted attribute, use the unshortened form. The inspected [StringHelper implementation](https://github.com/joomengine/Joomla-Service-Directory/blob/d25ca95084d79e552e2ae99f67011679d41d3ad4/libraries/vendor_joomservice/JoomService.Joomla/src/Utilities/StringHelper.php#L284-L326) removes tags and encodes the result; [shortening](https://github.com/joomengine/Joomla-Service-Directory/blob/d25ca95084d79e552e2ae99f67011679d41d3ad4/libraries/vendor_joomservice/JoomService.Joomla/src/Utilities/StringHelper.php#L65-L106) may add tooltip markup. A literal angle-bracket expression that must survive as text has a different contract from stripping markup. Verify the appropriate native helper for the intended result. Do not use plain-text sanitization in place of URL scheme validation, JavaScript/JSON encoding or rich-HTML filtering. Translate before output handling, and do not encode a value twice when its input contract already says it is encoded for that context.

## Review the maintained source and its result

Before delivery, review saved GUI bodies and Powers as code, not just as database payloads. For each affected behavior:

1. **Source ownership:** name the owning record and hook and confirm that model, controller, view and presentation responsibilities are not mixed. Check native helper reuse, data/settings ownership, meaningful method boundaries, Joomla-style PHPDoc and readable layout formatting.
2. **Compiled placement:** reopen the saved source, compile, and inspect the corresponding generated method, variable scope, imports and asset order. Lint the affected generated PHP. If surprising code is generated rather than authored, trace the compiler source and record it separately; do not patch generated files or duplicate behavior in a different hook to hide it.
3. **Class-family acceptance:** apply the [required class architecture](../super-powers/workflows/design-a-service.md#required-class-architecture-for-custom-powers) before writing or materially changing Powers. JCB's Data family is a design reference, not a mandatory runtime dependency. Require a responsibility, caller, dependency and namespace-to-folder map. After compilation, check every changed Power against it, including its [editable relationships and emitted declaration](../super-powers/workflows/design-a-service.md#match-the-shipped-class-declaration). A catch-all Service folder or a broken responsibility boundary is a review failure, not cleanup to leave for later.
4. **Installed behavior:** exercise the actual consumer, not just the compiler screen. Check populated and empty data, and where the changed feature emits text, labels with quotes, ampersands and non-ASCII characters. For an asset change, check that the intended scripts/styles load in order. Record what ran and what did not.

**Mandatory helper-reuse review:** inspect the maintained authored code throughout a new component, or the affected records and consumers for an existing component change. Include PHP in saved GUI fields, Custom Code, views, Templates, Layouts, Powers and other authored rendering sources, not only the PHP files directly edited. Search for `htmlspecialchars(` and equivalent repeated plain-text sanitization logic; trace each occurrence to its real owner and replace applicable authored call sites with the native view/StringHelper call. A raw primitive in the shared implementation, a context-specific justified exception, and compiler/vendor-generated code are not violations merely because they match the search. Also review repeated domain rules, data access, conversions, and utility implementations against the shared catalogue. Review repeated JPK/SPK references as part of the same source inspection. Consolidate repeated references to the same verified alias within each emitted file, preserving the dependency and translation extraction; inspect distinct generated consumer files and naming conflicts rather than deleting tokens globally. Fix the maintained JCB source, regenerate and check the emitted consumers; do not mass-replace blindly or patch generated files. Test representative populated, empty and special-character values in the actual rendered context, including text and quoted attributes where applicable. No unjustified repeated implementation or direct plain-text escaping remains in scope at delivery.

Remove tracing probes and carry lasting corrections back to the owning JCB source. Rebuild after corrections so the delivered extension is reproducible.
