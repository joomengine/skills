# Integrate a component with Joomla Privacy

Use JCB's **Privacy** tab on each relevant Admin View to connect component data to Joomla's Privacy Suite. Joomla owns the request, confirmation, export and removal lifecycle. JCB owns the component-specific integration and generates it at compilation. The application owns the decisions about which data belongs to a person, who may access it, and which data must be removed or anonymized.

This is the native authoring and runtime acceptance contract for Joomla 6. Use the [latest JCB](../../standards/version-policy.md) and its matching bundled privacy definitions. The examples below describe the required result; the acceptance checks establish that result for the build being delivered.

## 1. Design the privacy coverage with the Admin Views

Apply this when a component stores data relating to a Joomla user, including child tables, linked records and workflow-managed rows. Start with the [component architecture](component-architecture.md) and [application identities](application-identities.md). Keep each separately persisted collection attached through its owning Admin View, even when it has no menu entry.

For every such table, establish:

- Which actual Joomla account is the data subject, independent of the person who entered the record.
- Which persisted relationship identifies that account. A Joomla account has a numeric user ID; a component entity has its own application GUID. A JCB definition GUID identifies an authoring record, not an installed user or entity.
- Which fields contain personal data, including information inside structured fields, related records and managed files. Decide which view owns each item of data.
- The intended export access, removal permission, and deletion or anonymization policy. Anonymization must remove the identifying values while retaining only the data legitimately needed.
- What happens to the links and children when a parent is removed. Follow the actual relationship and retention rules; activating the parent is not a substitute for configuring its independently stored children.

For example, a member portal may have a Member Admin View linked to a Joomla account, a Contact Details child, and an Account Mapping view. The staff user who creates a Member is not necessarily that Member's account. Configure the Member and its child records around the member's account, not around the staff editor. Apply the same ownership rule to every data-entry path.

## 2. Prepare the native authoring integration

There are three distinct plugin roles:

| Extension or definition | Where it belongs | Purpose |
| --- | --- | --- |
| **Content – Componentbuilder Privacy Tabs** (`plg_content_componentbuilderprivacytabs`) | JCB authoring site; installed and enabled | Adds the Privacy tab and its configuration to the Admin View editor. |
| **Extension – Componentbuilder Privacy Compiler** (`plg_extension_componentbuilderprivacycompiler`) | JCB authoring site; installed, enabled and selected for compiler activation | Collects the configured views and generates component-specific privacy integration. |
| **Global Privacy J6** | Editable JCB Joomla Plugin definition | Shared source for the component's generated Joomla Privacy plugin. |

1. In the authoring Playground, confirm the two bundled JCB companion plugins are enabled in Joomla's Plugins manager.
2. Open **Joomla Component Builder → Options → Global → Activate Compiler Plugins**. Include the Privacy Compiler; preserve the other required compiler selections. See [compiler plugin activation](compiler-plugins.md).
3. In JCB's Joomla Plugins record list, locate **Global Privacy J6** (GUID `6618d863-8751-4476-931a-5599fb9da7bb`). This is the reusable Joomla 6 blueprint, with the component-name placeholder, privacy plugin group and its event methods. Acquire the definition with dependencies through [entity reuse](../../standards/entity-reuse.md) if it is not already present.
4. In the settings of **Content – Componentbuilder Privacy Tabs**, select **Global Privacy J6** in **Plugins** and save. The Privacy tab also presents the shared selection when it has not been established. Select the definition by its identity in the editor, not a numeric record ID copied from another site or the ID of an installed extension.
5. Open an Admin View attached to the component. Confirm its **Privacy** tab is available and the shared plugin is selected. The same definition supplies the integration for all activated views in the component; no separate runtime plugin is needed per view.

Leave the shared definition, its methods and the authoring plugins maintained by JCB. Component-specific behavior is configured on the owning Admin Views. Do not implement a separate request screen, request tracker, SQL-driven export/removal action or duplicate Joomla event pipeline.

## 3. Configure each Admin View

Open **JCB → Admin Views → the owning view → Privacy**. Set **Activate = Yes** for the view that participates. Set **Permissions = Yes** to use the generated privacy actions and configure the applicable ACL. Use **Anonymize** and **User Link** according to the following sections. Save, reopen and verify the selection and field values. The tab configuration is stored in the Admin View's `params.privacy`; keep it with the maintained authoring workspace and verify it after restoring or importing source.

### Choose the User Link by actual data ownership

| User Link | Configuration | Use when |
| --- | --- | --- |
| **Created By** (`1`) | Uses the view's persisted `created_by` | The creator is the actual data subject, such as a self-service profile created by its owner. |
| **Other User Field** (`2`) | Select the attached Field that stores the actual Joomla user ID | An operator creates records for another user, or a mapping associates a component entity with a Joomla account. A Joomla User Field storing the numeric account ID is appropriate. |
| **Custom** (`3`) | Supply the PHP query condition using the native `$query`, `$db` and request `$user` context | Ownership is expressed through a different relationship, including an entity GUID mapped to a Joomla account. Follow the actual schema. |

For Other User Field, select the concrete JCB Field, not its Field Type. An entity GUID or link to an employee/member table is not automatically a Joomla account ID. For example, in the Demo User Entity Map, select the **User ID [User]** Field (`user_id`) when the mapped account is the subject; it is the numeric Joomla account ID, even when a staff member created the mapping.

The Custom field is a query-building hook, not a new controller, and takes PHP statements without PHP opening/closing tags. For a view with a real numeric `owner_user_id` column, the condition is:

```php
$query->where($db->quoteName('owner_user_id') . ' = ' . $db->quote($user->id));
```

Prefer Other User Field for that simple direct relationship if the Field is selectable. For an indirect relation, add the narrowly scoped query conditions that resolve the subject through the persisted relationship. For example, if a Contact Details row stores a Member GUID in `member`, and the related Member table stores the Joomla account in `user_id`, select only Contact Details rows whose `member` occurs among Member GUIDs belonging to the request user. Keep this condition in the Privacy tab's Custom query hook, not in the layout or controller. Use Joomla's query API, quoted identifiers and safely bound/quoted values; derive the account from the supplied request user, never the current administrator session or a submitted user ID. For every mode, the result must be the exact set of records belonging to the request subject, including no rows for an unmatched subject. Use the same ownership selection for export and removal.

### Configure permissions

Keep normal view access and privacy access distinct. With permissions enabled, the compiler adds the view-specific privacy actions (`<view>.privacy.access` and `<view>.privacy.delete`, using the singular view code name) to the component's access configuration. Ensure the Admin View has its intended normal access/actions configured so the privacy permissions are generated and can be assigned.

In the installed component's **Options → Permissions**, assign the appropriate Joomla groups the normal component/view access and the generated privacy access/delete actions. Review any broader core access/delete grants as well as action-specific grants; Joomla resolves ACL including inherited denies. Privacy access determines whether the subject's data may be exported; privacy delete determines whether its removal request may proceed. The generated list/model access and field-level permissions still apply. Check group inheritance, record access levels, configured field ACL and the actual request subject, not just the operator's permissions to manage the Privacy Suite.

Do not grant an unrelated user Super User privileges to make an export pass. Verify both allowed ordinary accounts and deliberately denied accounts. A removal request must not bypass the applicable privacy policy.

### Choose deletion or anonymization

**Anonymize = No:** JCB's generated removal path deletes the matched view records. Use this when the records no longer need to exist.

**Anonymize = Yes:** in **Anonymize Fields**, add one row for each concrete attached Field to be anonymized and its replacement value. Use valid values for the field's storage, validation and requiredness. The generated integration must persist the configured replacements, retain the intended non-personal data and archive the resulting rows (`published = 2`). The original identifying values must not remain in the anonymized data.

| Field example | Replacement | Why |
| --- | --- | --- |
| Optional email text field | `anonymous@example.invalid` | Removes the original email without manufacturing a deliverable address. |
| Display-name text field | `Anonymous` | Fixed non-identifying display value, where the field permits it. |
| Non-identifying reference text field being anonymized | `RANDOM` | Requests JCB's generated eight-character random key rather than a fixed literal; choose a field compatible with the generated key and validate constraints. |

These are examples, not universal defaults. An email, phone, identifier or other Field may need a different valid replacement. Review uniqueness, required fields, relationship integrity, stored encodings and all personal fields. Keep original record identifiers where required for retained relationships; do not casually randomize a component GUID or account link. If the retained link or other data still identifies the person, include its handling in the privacy design. Archive is not a substitute for anonymization. Independently owned child records, files or external data need their own appropriate lifecycle treatment.

Save the Privacy tab and verify all mapped Field identities and replacement values. Do not perform removal through an arbitrary SQL script, a frontend JavaScript task or an installer event.

## 4. Compile and distribute the native integration

1. Compile the component in JCB with the Privacy Compiler active. Confirm the compiler resolves the shared Global Privacy definition and includes every activated Admin View. Inspect the component and generated Privacy plugin installer archives.
2. In the generated component, trace the privacy helper methods in the component Helper and the generated list model's `getPrivacyExport()`. The helper resolves the request subject and applies the configured link and permissions; the generated model returns the exact selected records. Removal delegates to the corresponding generated Table operation, including the selected deletion/anonymization policy.
3. The compiler emits the component-specific runtime plugin using the shared Global Privacy definition. Its Joomla Privacy event handlers (`onPrivacyCanRemoveData`, `onPrivacyExportRequest`, `onPrivacyRemoveData`) connect to the component helper. For Joomla 6 the event contracts are `CanRemoveDataEvent`, `ExportRequestEvent` and `RemoveDataEvent`. Keep the target-version native contract and let JCB generate the event code and language keys.
4. Install the component and its generated Privacy plugin ZIP on the consumer Joomla site, or include both in the intended package installer. Enable the component's generated **privacy** group plugin in Joomla's Plugins manager. The two JCB authoring companion plugins are build prerequisites, not runtime requirements for the consumer.
5. Set the consumer ACL, then exercise Joomla's Privacy Suite. Repeat after recompilation or a clean restore. Ensure the delivered source retains the Privacy settings and that the runtime plugin is part of the delivery, not just present on the authoring site.

Keep edits in the native JCB records. Generated PHP is an inspection target, not the maintained implementation. If installed behavior differs from this contract, preserve the source and test evidence, report the problem, and address it in its owning source with the appropriate authorization rather than layering a component-specific workaround on top.

## 5. Verify the real request lifecycle in Playground

Use an isolated [Playground](../../testing/playground/README.md) with fictional accounts, records and local email capture. Do not test removal against production data. Use Joomla's normal **Users → Privacy → Requests** workflow (including request confirmation), not a direct helper call as the sole test. Check the real component export domains in the XML from **Export Data** or **Email Data Export**, and the actual persisted values following **Delete Data**. Use the local mail catcher for email tests. The administrator's success notification alone does not establish that the data is correct.

Create at least two ordinary authorized Joomla users and a denied user. Use distinctive personal values and record IDs; deliberately have a staff user create some of another user's rows to prove the relationship rather than the creator. For each configured mode, run the applicable checks:

| Test | Required outcome |
| --- | --- |
| Pending/unconfirmed request | Joomla does not execute the export or removal before the applicable confirmation. |
| Allowed export for A, then B | Each XML domain contains exactly that user's eligible records and permitted fields; neither can receive the other's data. |
| No matching rows | No component data is disclosed and unrelated rows remain unchanged. |
| Other User Field and Custom ownership | Staff-created records are exported for the linked subject, not the staff creator. |
| Many matching records | Use interleaved IDs belonging to different accounts and more than 500 matching rows; the complete export includes every eligible row of the subject, no others and no duplicates. |
| Denied export/removal | Normal view, privacy and applicable field ACL are respected. No unauthorized values are disclosed or modified. |
| Allowed delete | The exact matched records configured for deletion are gone; other users' records and unrelated data remain intact. |
| Allowed anonymize | Reopen/read the stored rows: fixed or random replacements actually persisted, old identifying values are absent, retained fields are intact and the result is archived. |
| Removal fails or cannot complete | Joomla must not claim successful anonymization or deletion of data that remains identifiable. |
| Related records, repeated operation | Required child/link/file handling is correct; repeated execution does not damage unrelated data or recreate removed data. |
| Fresh compile/install and source restore | The same ownership, permission and removal policy is reproduced by JCB. |

Use separate fixtures for delete and anonymize, and test export before removal. Validate each view and each enabled data access path, including field permissions and stored structured values where relevant. Record the target Joomla/JCB versions, configuration choices, generated artifacts, actual request results and verified persisted data. Keep the component's delivery subject to the [integration acceptance workflow](validate-and-integrate.md).

## 6. Native reference sources

Use the shipped Demo's Admin Views (for example [Look](https://github.com/joomengine/packages/blob/762a64daf528a7fcea2ea4aeb9a29d02abf71ce6/src/admin_view/93a34bf3-aa25-4a14-8496-ae7d0340e0b9/item.json)) to inspect real view/Field relationships and configure privacy for the actual component's domain. Demo is a reference for composition, not a requirement to copy its business data or privacy choices.

- [Global Privacy J6 editable definition](https://github.com/joomengine/packages/blob/762a64daf528a7fcea2ea4aeb9a29d02abf71ce6/src/joomla_plugin/6618d863-8751-4476-931a-5599fb9da7bb/item.json): the shared plugin and its method dependencies. Preserve the component-name placeholder and native event methods.
- [JCB package v6.2.1](https://github.com/joomengine/pkg-component-builder/tree/v6.2.1): the bundled Privacy Tabs and Privacy Compiler companion plugins. Inspect their form and compiler event integration when tracing the authoring contract.
- [JCB Joomla 6 privacy event compiler](https://github.com/joomengine/Joomla-Component-Builder/blob/dac8ea21d6969e706863026d3decd5a2746127c4/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Compiler/Architecture/JoomlaSix/Plugin/Privacy.php): the reviewed native event conversion for the shipped definition.

Source references were inspected on 23 December 2026; they identify the native architecture, not a certification of the complete acceptance matrix on a particular release. Resolve the current release and verify the complete installed behavior before delivery.
