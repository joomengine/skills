#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
work=$(mktemp -d); trap 'rm -rf -- "$work"' EXIT
passed=0
expect() {
	local expected=$1 label=$2 status=0; shift 2
	"$@" > "$work/output" 2>&1 || status=$?
	if [[ $status != "$expected" ]]; then printf 'FAIL: %s (expected %s; got %s)\n' "$label" "$expected" "$status" >&2; cat "$work/output" >&2; exit 1; fi
	passed=$((passed+1)); printf 'PASS: %s\n' "$label"
}
edit() { jq "$2" "$1" > "$work/edit.json"; mv "$work/edit.json" "$1"; }
reset() { rm -rf "$work/package"; cp -R "$root/packages/examples/minimal-repository" "$work/package"; }
reset
component=$(jq -r 'keys[0]' "$work/package/index/joomla-component.json")
view=$(jq -r 'keys[0]' "$work/package/index/admin-view.json")
field=$(jq -r 'keys[0]' "$work/package/index/field.json")
component_item="$work/package/src/joomla_component/$component/item.json"
field_item="$work/package/src/field/$field/item.json"
child="$work/package/src/admin_view/children/$view/admin-fields.json"
custom="$work/package/src/custom_code/aidocPackageReadme/item.json"
# A synthetic external index tests typed membership only, not a fetched core claim.
mkdir "$work/external"
jq -n '{"201327fe-3067-4316-a155-3fe2a52e05c0":{guid:"201327fe-3067-4316-a155-3fe2a52e05c0"}}' > "$work/external/index.json"
command=(bash "$root/tools/validate-package-repository.sh" "$work/package" --with "$work/external")
expect 0 'complete package graph and typed external dependency pass' "${command[@]}"
expect 2 'missing external Field Type is unresolved, not malformed' bash "$root/tools/validate-package-repository.sh" "$work/package"
edit "$field_item" '.xml={wrong:"object"}'
expect 1 'JSON-stored Field XML must retain scalar text' "${command[@]}"
reset
edit "$child" '.addfields|=tojson'
expect 1 'encoded subform string is rejected' "${command[@]}"
reset
edit "$child" '.addfields={bad:42}'
expect 1 'nonobject subform row is rejected' "${command[@]}"
reset
edit "$component_item" '.unknown_export_field="invented"'
expect 1 'unknown projected field requires source review' "${command[@]}"
reset
edit "$field_item" '.guid="00000000-0000-4000-8000-000000000001"'
expect 1 'item identity must agree with index key' "${command[@]}"
reset
edit "$work/package/index/field.json" 'with_entries(.value.path="../outside")'
expect 1 'traversing index path is rejected' "${command[@]}"
reset
cp "$field_item" "$work/outside.json"; rm "$field_item"; ln -s "$work/outside.json" "$field_item"
expect 1 'escaping item symlink is rejected' "${command[@]}"
reset
printf '{}\n' >> "$field_item"
expect 1 'multiple JSON item roots are rejected' "${command[@]}"
reset
printf '{}\n' >> "$work/package/index/field.json"
expect 1 'multiple JSON index roots are rejected' "${command[@]}"
reset
edit "$custom" '."@dependencies"[0].table="#__componentbuilder_field"'
expect 1 'dependency entity/table mismatch is rejected' "${command[@]}"
reset
edit "$custom" '."@dependencies"[0].direction="sideways"'
expect 1 'unknown dependency direction is rejected' "${command[@]}"
reset
edit "$custom" '."@dependencies"[0].value="[[[missing_placeholder]]]"'
expect 2 'missing natural-key dependency remains unresolved' "${command[@]}"
reset
edit "$custom" '."@dependencies" += [."@dependencies"[0]]'
expect 1 'duplicate dependency descriptors are rejected' "${command[@]}"
reset
edit "$field_item" '.fieldtype="00000000-0000-4000-8000-000000000001"|."@dependencies"=[]'
expect 2 'source Table reference checked even if metadata omitted' "${command[@]}"
reset
asset_child="$work/package/src/joomla_component/children/$component/component-files-folders.json"
edit "$asset_child" '."@dependencies"|=map(if .entity=="file" then .pointer="wrong" else . end)'
expect 1 'asset pointer must match the normalized key spelling' "${command[@]}"
reset
edit "$asset_child" '."@dependencies"|=map(if .entity=="file" then .target="unknown" else . end)'
expect 1 'asset target must be a supported scope' "${command[@]}"
reset
asset=$(jq -r 'to_entries[0].value.path' "$work/package/index/file_folder.json")
rm "$work/package/$asset"
expect 1 'missing raw asset is rejected' "${command[@]}"
reset
mkdir -p "$work/package/src/field/unindexed"; cp "$field_item" "$work/package/src/field/unindexed/item.json"
expect 1 'unindexed root record is rejected' "${command[@]}"
reset
mkdir -p "$work/package/src/admin_view/children/unindexed"; cp "$child" "$work/package/src/admin_view/children/unindexed/admin-fields.json"
expect 1 'unindexed owned child is rejected' "${command[@]}"
reset
cp -R "$work/package" "$work/overlay"
expect 0 'ordered same-item overlays preserve every occurrence' "${command[@]}" --with "$work/overlay" --report "$work/report.json"
expect 0 'report selects first occurrence and retains shadowed source' jq -e 'all(.resolution[]|select(.entity!="fieldtype"); .selected.order==0 and (.shadowed|length)==1 and .shadowed[0].order==2)' "$work/report.json"
# Same GUID, different entity cannot satisfy a fieldtype reference.
mkdir "$work/wrong-domain"; cp "$work/external/index.json" "$work/wrong-domain/super-powers.json"
expect 2 'Power GUID cannot satisfy a Field Type dependency' bash "$root/tools/validate-package-repository.sh" "$work/package" --with "$work/wrong-domain"
reset
edit "$component_item" '{guid}'
expect 1 'identity-only record cannot satisfy modeled-field cardinality' "${command[@]}"
reset
edit "$child" '.addfields|=with_entries(.value.order_list={bad:"shape"})'
expect 1 'nested scalar form field cannot contain an object' "${command[@]}"
reset
asset=$(jq -r 'to_entries[]|select(.key|endswith(".txt"))|.value.path' "$work/package/index/file_folder.json")
: > "$work/package/$asset"
expect 1 'empty raw asset is rejected by JCB reader compatibility check' "${command[@]}"
printf '0' > "$work/package/$asset"
expect 1 'literal zero raw asset is PHP-empty and rejected' "${command[@]}"
reset
# Mutate a disposable copy of the transport fixture. These are policy checks, not new import constraints.
if command -v php >/dev/null 2>&1 && php -r 'exit(extension_loaded("simplexml") ? 0 : 1);'; then
	profile=(php "$root/tools/check-component-architecture.php" "$work/package" "$component")
	view_item="$work/package/src/admin_view/$view/item.json"
	edit "$view_item" '.add_php_getform=1 | .php_getform="[CUSTOMCODE=setGUIDFormPower]" |
		.add_php_before_save="1" | .php_before_save="[CUSTOMCODE=saveGUIDPower]"'
	expect 1 'a valid transport fixture still lacks a row GUID' "${profile[@]}" --no-links
	edit "$field_item" '.xml="<field type=\"text\" name=\"guid\" />" | .datatype="VARCHAR" |
		.datalenght="Other" | .datalenght_other="36" | .indexes="1" | .null_switch="NOT NULL"'
	expect 0 'standalone entity with row GUID and enabled hooks' "${profile[@]}" --no-links
	edit "$view_item" '.add_php_getform=0'
	expect 1 'disabled getForm hook cannot pass on token text' "${profile[@]}" --no-links
	edit "$view_item" '.type=2'
	custom_map="$work/package/src/joomla_component/children/$component/component-custom-admin-views.json"
	desk=00000000-0000-4000-8000-000000000043
	printf '{"joomla_component":"%s","addcustom_admin_views":[{"customadminview":"%s"}]}\n' "$component" "$desk" > "$custom_map"
	expect 0 'read-only and custom views prompt a writer review' "${profile[@]}" --no-links
	grep -Fq 'REVIEW: Note is read-only' "$work/output"
	grep -Fq "Custom Admin View $desk" "$work/output"
	edit "$custom_map" '.addcustom_admin_views|=tojson'
	expect 2 'an unreadable custom attachment map cannot pass' "${profile[@]}" --no-links
	rm "$custom_map"
	edit "$view_item" '.type=1 | .add_php_getform=1 | .php_before_save=""'
	expect 1 'enabled save hook with missing token fails' "${profile[@]}" --no-links
	edit "$view_item" '.php_before_save="[CUSTOMCODE=saveGUIDPower]"'
	edit "$field_item" '.indexes=2'
	expect 1 'ordinary index cannot enforce row uniqueness' "${profile[@]}" --no-links
	edit "$field_item" '.indexes=1 | .null_switch="NULL"'
	expect 1 'nullable row GUID fails' "${profile[@]}" --no-links
	edit "$field_item" '.null_switch="NOT NULL"'
	edit "$child" '.addfields["0"].alias=1'
	expect 1 'alias placement cannot provide the row GUID' "${profile[@]}" --no-links
	edit "$child" '.addfields["0"].alias=0 | .addfields["0"].list=2'
	expect 1 'non-database GUID placement fails' "${profile[@]}" --no-links
	# Fixture-only self-reference. Field name alone says nothing about the stored key.
	relation=00000000-0000-4000-8000-000000000042
	relation_item="$work/package/src/field/$relation/item.json"
	mkdir -p "$(dirname "$relation_item")"
	jq --arg id "$relation" '.guid=$id | .indexes=2 |
		.xml="<field type=\"ModalSelect\" name=\"parent\" sql_title_key=\"guid\" />"' "$field_item" > "$relation_item"
	edit "$child" ".addfields[\"0\"].list=1 | .addfields[\"1\"]={field:\"$relation\",list:1}"
	expect 0 'indexed typed parent GUID and selector agree' "${profile[@]}" Note.parent=Note
	expect 1 'unattached target fails' "${profile[@]}" Note.parent=Missing
	expect 1 'row identity cannot double as a relationship' "${profile[@]}" Note.guid=Note
	edit "$relation_item" '.store=1'
	expect 1 'JSON storage cannot supply a scalar GUID link' "${profile[@]}" Note.parent=Note
	edit "$relation_item" '.store=0 | .datatype="BIGINT"'
	expect 1 'numeric reference fails even with a GUID selector and row GUID' "${profile[@]}" Note.parent=Note
	edit "$relation_item" '.datatype="VARCHAR" | .indexes=0'
	expect 1 'unindexed relationship fails' "${profile[@]}" Note.parent=Note
	edit "$relation_item" '.indexes=2 | .xml |= sub("guid";"id")'
	expect 1 'numeric modal selector fails even with string storage' "${profile[@]}" Note.parent=Note
	edit "$relation_item" '.xml="<field name=\"id\" type=\"text\" />"'
	expect 1 'Joomla primary key cannot be declared as a GUID link' "${profile[@]}" Note.id=Note
	edit "$relation_item" '.xml="<field name=\"parent\" type=\"text\" multiple=\"true\" />"'
	expect 1 'multiple control fails the scalar link profile' "${profile[@]}" Note.parent=Note
	edit "$relation_item" '.xml="<field name=\"parent\" type=\"text\" filter=\"INT\" />"'
	expect 1 'explicit integer filter fails on a GUID link' "${profile[@]}" Note.parent=Note
	edit "$relation_item" '.xml="<field name=\"parent\" type=\"ModalSelect\" sql_title_table=\"#__###component###_note\" sql_title_key=\"guid\" urlSelect=\"index.php?titleKey=id\" />"'
	expect 1 'numeric modal route contradicts GUID title key' "${profile[@]}" Note.parent=Note
	expect 1 'internal modal with component placeholder cannot be left undeclared' "${profile[@]}" --no-links
	edit "$relation_item" '.xml |= sub("titleKey=id";"titleKey=guid")'
	expect 0 'declared internal modal with GUID route passes' "${profile[@]}" Note.parent=Note
	edit "$relation_item" '.xml="<!DOCTYPE field><field name=\"parent\" />"'
	expect 2 'unsupported Field XML cannot produce a pass' "${profile[@]}" Note.parent=Note
	mv "$relation_item" "$work/outside.json"
	ln -s "$work/outside.json" "$relation_item"
	expect 2 'component check refuses an out-of-tree Field' "${profile[@]}" Note.parent=Note
	grep -Fq 'out-of-tree' "$work/output" || { printf 'Missing path confinement diagnostic.\n' >&2; exit 1; }
	reset
else
	printf 'SKIP: component architecture regressions require PHP and SimpleXML.\n'
fi
# Generator rejects executable expressions and never includes inspected PHP.
if command -v php >/dev/null 2>&1 && php -r 'exit(extension_loaded("tokenizer") && extension_loaded("simplexml") ? 0 : 1);'; then
	source_dir="$work/source"; base="$source_dir/libraries/vendor_jcb/VDM.Joomla/src"
	mkdir -p "$base/Componentbuilder/Package/Example/Remote" "$base/Abstraction/Remote" "$source_dir/admin/forms"
	cat > "$base/Componentbuilder/Table.php" <<'PHP'
<?php
file_put_contents(__DIR__ . '/EXECUTED', 'must not run');
class Table { protected array $tables = ['example'=>['guid'=>['name'=>'guid','type'=>'text','store'=>null,'db'=>['type'=>'VARCHAR(36)','default'=>''],'link'=>null]]]; }
PHP
	cat > "$base/Abstraction/Remote/Config.php" <<'PHP'
<?php
class Config { protected array $map=[]; protected array $ignore=['access']; protected array $children=[]; protected string $guid_field='guid'; protected string $settings_name='item.json'; }
PHP
	cat > "$base/Componentbuilder/Package/Example/Remote/Config.php" <<'PHP'
<?php
class Config { protected string $table='example'; protected string $index_path='index/example.json'; protected string $src_path='src/example'; }
PHP
	printf '%s\n' '<form><fieldset><field name="guid" type="text" required="true" default=""/></fieldset></form>' > "$source_dir/admin/forms/example.xml"
	git -C "$source_dir" init -q
	git -C "$source_dir" add .
	git -C "$source_dir" -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm Fixture
	expect 0 'safe literal metadata generator accepts pinned miniature source' bash "$root/tools/generate-package-contracts.sh" "$source_dir" "$work/generated"
	expect 0 'metadata generation never executes inspected PHP' test ! -e "$base/Componentbuilder/EXECUTED"
	expect 0 'generated contract preserves database and form metadata' jq -e '.fields.guid.table_metadata.db.type=="VARCHAR(36)" and .fields.guid.form[0].attributes.required=="true"' "$work/generated/reference/example.json"
	sed -i "s/\x27guid\x27;/strtoupper(\x27guid\x27);/" "$base/Abstraction/Remote/Config.php"
	git -C "$source_dir" add .; git -C "$source_dir" -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm Unsupported
	expect 1 'metadata generator rejects nonliteral expressions' bash "$root/tools/generate-package-contracts.sh" "$source_dir" "$work/rejected"
	expect 0 'failed generation publishes no partial output' test ! -e "$work/rejected"
else
	printf 'SKIP: package generator regressions require PHP tokenizer and SimpleXML.\n'
fi
printf 'Passed %s total package regression checks.\n' "$passed"
