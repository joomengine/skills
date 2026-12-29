# Create and link Joomla users from a JCB subform

**Required native feature for this workflow:** use the Demo's **`Data.UsersSubform`** pattern when saving a component entity must create or edit real Joomla accounts and link them to that record. Select it during [component architecture](component-architecture.md#native-feature-decisions), before writing account-handling PHP. Use a [relationship selector](modal-relationships.md) when the task only selects existing users, and [`Data.Subform`](normalized-subforms.md) when the rows are ordinary component data. Those are different operations.

## Pull the Demo authoring records

These links pin the inspected public Demo J6 blueprint. Resolve the current release under the [version policy](../../standards/version-policy.md) for a new build.

| JCB record | What to retain or adapt |
| --- | --- |
| [Look Admin View and its Field attachments](https://github.com/joomengine/packages/blob/762a64daf528a7fcea2ea4aeb9a29d02abf71ce6/src/admin_view/children/93a34bf3-aa25-4a14-8496-ae7d0340e0b9/admin-fields.json) | Attach the Users Field to the owning edit view as a non-database field (Demo: `list=2`). Keep the parent's own GUID. |
| [Users Field](https://github.com/joomengine/packages/blob/762a64daf528a7fcea2ea4aeb9a29d02abf71ce6/src/field/c61285fd-2e35-4605-869f-66d2fbd70004/item.json) | Pull the repeated subform and its nested Fields together: hidden user ID, hidden mapping GUID, name, username, email, password, password confirmation, and [hidden entity type](https://github.com/joomengine/packages/blob/762a64daf528a7fcea2ea4aeb9a29d02abf71ce6/src/field/8a64b899-6cb9-4ba3-bed1-559675f8d20b/item.json). Keep Expert storage (`store=6`) and both model handlers. |
| [User Entity Map Admin View](https://github.com/joomengine/packages/blob/762a64daf528a7fcea2ea4aeb9a29d02abf71ce6/src/admin_view/60b7b30d-9229-4ce2-b055-9efbb7ac4cea/item.json) | Include its schema and Field attachments in the component. The link uses `entity` for the parent's GUID, `guid` for the mapping row's identity, and `user_id` for Joomla's numeric account ID. Keep these identities distinct. The map does not store account passwords. |
| [Component Global Configuration](https://github.com/joomengine/packages/blob/762a64daf528a7fcea2ea4aeb9a29d02abf71ce6/src/joomla_component/children/1c20aec5-bf1a-44e7-9deb-d1c920ca591d/component-config.json) | Attach [Look Groups](https://github.com/joomengine/packages/blob/762a64daf528a7fcea2ea4aeb9a29d02abf71ce6/src/field/104f8410-a07e-4cf8-aad5-2b4db7c6864c/item.json) to the **Group Selection** tab. This is a Joomla `usergrouplist` with `multiple="true"` and `checksuperusergroup="1"`. Its parameter name is `look_groups`. Select the actual low-privilege groups in the installed component's Options; numeric group IDs are site-specific. |

Use [entity reuse](../../standards/entity-reuse.md) to acquire the records and dependencies. Keep the Data Factory Super Power key so JCB resolves `Data.UsersSubform` and its dependencies. Maintain the implementation in the JCB Field and configuration, then compile. Joomla's Users model owns the account save, not the component's mapping table.

## Wire the Expert model handlers

The [Demo Field](https://github.com/joomengine/packages/blob/762a64daf528a7fcea2ea4aeb9a29d02abf71ce6/src/field/c61285fd-2e35-4605-869f-66d2fbd70004/item.json#L7-L11) uses this get handler in `on_get_model_field`:

```php
[[[field]]] = Super___9d76b8dc_3883_4755_b11c_131d19ca8a53___Power::_('Data.UsersSubform')
	->table('user_entity_map')
	->get($item->guid ?? '', 'entity', 'users', ['user_id', 'guid', 'name', 'username', 'email', 'entity_type']);
```

Its `on_save_model_field` passes the submitted collection to the same adapter:

```php
if (isset($data['users']))
{
	Super___9d76b8dc_3883_4755_b11c_131d19ca8a53___Power::_('Data.UsersSubform')
		->table('user_entity_map')
		->set([[[field]]] ?? [], 'guid', 'entity', $data['guid'] ?? '');
}
```

These are the reference hooks, not an authorization layer. Before calling the save handler for a new feature, validate the complete collection and require a valid parent GUID. Derive the trusted `entity_type` on the server for that view; the Demo's hidden Field defaults to `###view###`, which supplies the form value, not authorization. For a view called `member`, pair that entity type with `member_groups` in Component Global Configuration. Select the table and link names from the authored schema, not the request.

The adapter loads details for the mapped accounts without returning passwords in the Demo's get projection. It updates accounts already linked to the parent and delegates account creation and updates to the JCB user helper. Removal from this complete collection unlinks the mapping row; it does not delete the Joomla account or revoke its groups. An omitted field is left alone by the Demo guard. A submitted empty collection clears the links, so validate input and authorize the unlink operation before saving. Do not treat `set()` as proof that both account and mapping persisted: check both outcomes. See [UsersSubform in core JCB](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/libraries/vendor_jcb/VDM.Joomla/src/Data/UsersSubform.php).

## Assign defaults and optionally delegate group selection

**Default:** configure the group list in Component Options. The adapter uses `<entity_type>_groups`. On paths where it assigns groups, it merges configured groups and any authorized supplied groups with existing membership. It is not a group-replacement or revocation workflow. Decide and verify the required default groups explicitly before allowing account creation; do not assume an empty setting produces the intended access.

**Optional:** only when the workflow calls for an operator to choose a group, attach a JCB list Field to each Users row (for example, `requested_group`). Populate it with the groups the current operator may assign in this feature. Leave it unselected to use the configured defaults. This is an adaptation, not a picker shipped in the Demo.

Apply Joomla ACL in the owning server-side save workflow before handing any rows to the adapter:

1. Require normal create/edit permission on the parent **and** an explicit account-operation permission for creating or editing Joomla users through this feature. Control group assignment separately. Grant those permissions only to the roles intended to perform them; parent edit access alone does not grant either permission. Protect edits to privileged accounts and changes to the operator's own membership.
2. Validate all rows before any account or link write. Build the permitted group set from trusted component policy and the current operator's Joomla ACL. Validate the configured default groups too. Only pass an optional selection as `groups` after checking that the group exists, is allowed for this operation and is not privileged. Remove the UI-only selector from the adapter input; construct the account payload from known fields and do not accept client-supplied group arrays or an entity type as authority.
3. Resolve edit targets from the parent's existing mappings and verify they match; do not use a submitted account ID to establish ownership. If permission is missing or a selection is invalid, report a validation or authorization error before the adapter runs. Enforce the same rules for every enabled save entry point. [Joomla's group picker](https://github.com/joomla/joomla-cms/blob/6.2-dev/libraries/src/Form/Field/UsergrouplistField.php#L74-L85) filters displayed options, not the submitted save.

Reuse the supported Field and model lifecycle; keep the permission and group policy in one component-owned operation if several screens share it. Do not add a parallel user database, direct writes to Joomla's user tables, or generated-file patches.

## Verify in Playground

Use disposable accounts and non-privileged test groups. Compile and install from the JCB source, then check the real edit form and Joomla Users:

- Add a user with no per-row selection. Verify the Joomla account, the configured default group membership and the mapping's parent GUID and numeric user ID.
- With delegated selection enabled, save with an authorized group. Verify defaults and the selected group are both present. Check a denied save in the permission test suite and confirm that neither account nor mapping is written.
- Reopen and edit a linked user. Verify the same numeric account ID and mapping GUID, no duplicate account, and no unintended membership or password change.
- Remove one row and confirm that only its mapping disappears. Save without the Users field and confirm mappings are unchanged.

The Demo wiring above is source-verified. Record installed results separately for your JCB/Joomla version and any delegated picker you add.
