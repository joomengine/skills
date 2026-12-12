<?php
/**
 * Check a new component's resolved Package projection. Read data only.
 * Run validate-package-repository.sh separately for the interchange contract.
 */
declare(strict_types=1);

const USAGE = 'Usage: php tools/check-component-architecture.php PACKAGE COMPONENT_GUID (--no-links | "Child.column=Parent" ...)';

if (($argv[1] ?? '') === '--help')
{
	echo USAGE, "\nUse exact Admin View name_single values and XML field names. Supply every internal link.\n",
		"Checks attached row GUIDs, hook switches and declared scalar GUID links. Review custom actions manually.\n";
	exit(0);
}

if ($argc < 4 || !extension_loaded('simplexml'))
{
	fwrite(STDERR, USAGE . "\nRequires PHP CLI with SimpleXML.\n");
	exit(2);
}

/** Read only canonical paths below the package root, including when following symlinks. */
function record(string $root, string $path, string $key, string $expected): array
{
	$file = realpath($root . '/' . $path);

	if (!$file || strpos($file, $root . '/') !== 0 || !is_file($file))
	{
		throw new RuntimeException("Missing or out-of-tree record: $path");
	}

	$item = json_decode(file_get_contents($file), true, 512, JSON_THROW_ON_ERROR);

	if (($item[$key] ?? null) !== $expected)
	{
		throw new RuntimeException("Unexpected $key in $path");
	}

	return $item;
}

/** Reject path components and malformed definition keys before reading any record. */
function definition(string $guid): string
{
	if (!preg_match('/^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/iD', $guid))
	{
		throw new RuntimeException('Expected a definition GUID.');
	}

	return $guid;
}

/** Never let a missing or encoded attachment map look like an empty list of records. */
function rows(array $record, string $key): array
{
	if (!is_array($record[$key] ?? null))
	{
		throw new RuntimeException("Expected a resolved $key collection.");
	}

	return $record[$key];
}

/** Inspect actual XML names, since a Field's package label can be unrelated to its column. */
function columns(string $root, string $view): array
{
	$map = record($root, "src/admin_view/children/$view/admin-fields.json", 'admin_view', $view);
	$result = [];

	foreach (rows($map, 'addfields') as $row)
	{
		if ((string) ($row['list'] ?? '') === '2' || !empty($row['alias']))
		{
			continue;
		}

		$id = definition($row['field']);
		$field = record($root, "src/field/$id/item.json", 'guid', $id);
		// Accept only a single Field fragment. Never expand entities or include external files.
		$xml = trim($field['xml']);
		$node = preg_match('/^<field\b/i', $xml) && stripos($xml, '<!DOCTYPE') === false
			? simplexml_load_string($xml, 'SimpleXMLElement', LIBXML_NONET | LIBXML_NOERROR | LIBXML_NOWARNING)
			: false;

		if ($node === false || $node->getName() !== 'field' || !isset($node['name']))
		{
			throw new RuntimeException("Review unsupported Field XML at $id in view $view.");
		}

		$name = (string) $node['name'];

		if ($name === '' || isset($result[$name]))
		{
			throw new RuntimeException("Empty or duplicate Field name '$name' in view $view.");
		}

		$length = $field['datalenght'] ?? '';
		$length = $length === 'Other' ? ($field['datalenght_other'] ?? '') : $length;
		$control = strtolower((string) $node['type']);
		$routes = (string) $node['urlSelect'] . ' ' . (string) $node['urlEdit'];
		$result[$name] = [
			'scalar' => (string) ($field['store'] ?? '') === '0'
				&& !in_array($control, ['', 'tag', 'subform', 'checkboxes', 'spacer', 'note'], true)
				&& !in_array(strtolower((string) $node['multiple']), ['1', 'true', 'multiple'], true)
				&& !in_array(strtoupper(trim((string) $node['filter'])), ['INT', 'INTEGER', 'UINT', 'ARRAY'], true),
			'internal' => strpos((string) $node['sql_title_table'], '#__###component###_') === 0,
			'localKey' => strtolower((string) $node['key_field']) === 'id'
				|| preg_match('/[?&]titleKey=id(?:[&#\s]|$)/i', $routes),
			'type' => strtoupper($field['datatype'] ?? '') . "($length)",
			'index' => (string) ($field['indexes'] ?? ''),
			'null' => $field['null_switch'] ?? '',
			'modal' => $control === 'modalselect',
			'key' => (string) $node['sql_title_key'],
		];
	}

	return $result;
}

try
{
	$root = realpath($argv[1]);
	if (!$root || !is_dir($root))
	{
		throw new RuntimeException('Expected a local Package directory.');
	}

	$component = definition($argv[2]);
	record($root, "src/joomla_component/$component/item.json", 'guid', $component);
	$path = "src/joomla_component/children/$component";
	$attached = record($root, "$path/component-admin-views.json", 'joomla_component', $component);
	$views = [];
	$errors = [];

	foreach (rows($attached, 'addadmin_views') as $row)
	{
		$id = definition($row['adminview']);
		$view = record($root, "src/admin_view/$id/item.json", 'guid', $id);
		$name = trim($view['name_single']);
		if ($name === '' || isset($views[$name]))
		{
			throw new RuntimeException("Empty or ambiguous Admin View name '$name'.");
		}

		$views[$name] = columns($root, $id);
		$guid = $views[$name]['guid'] ?? [];
		if (empty($guid['scalar']) || !preg_match('/^(VAR)?CHAR\((\d+)\)$/D', $guid['type'] ?? '', $match) || (int) $match[2] < 36
			|| $guid['index'] !== '1' || $guid['null'] !== 'NOT NULL')
		{
			$errors[] = "$name.guid needs plain scalar CHAR/VARCHAR storage for 36 characters, NOT NULL and Unique Key.";
		}

		if ((string) ($view['type'] ?? '') !== '2')
		{
			foreach (['php_getform' => 'setGUIDFormPower', 'php_before_save' => 'saveGUIDPower'] as $slot => $hook)
			{
				if ((string) ($view["add_$slot"] ?? '') !== '1' || substr_count($view[$slot] ?? '', "[CUSTOMCODE=$hook]") !== 1)
				{
					$errors[] = "$name needs one enabled $hook in $slot.";
				}
			}
		}
		else
		{
			echo "REVIEW: $name is read-only. Verify who creates its rows.\n";
		}
	}

	if (!$views)
	{
		throw new RuntimeException('No attached Admin Views. This profile requires a data component.');
	}

	$links = array_slice($argv, 3);
	$links = $links === ['--no-links'] ? [] : $links;
	$seen = [];
	foreach ($links as $link)
	{
		if (!preg_match('/^([^=]+)\.([A-Za-z_][A-Za-z0-9_]*)=([^=]+)$/D', $link, $parts))
		{
			throw new RuntimeException(USAGE);
		}

		[, $child, $column, $parent] = $parts;
		$ref = $views[$child][$column] ?? null;
		$target = $views[$parent]['guid'] ?? null;
		if (isset($seen[$child][$column]) || in_array(strtolower($column), ['guid', 'id'], true)
			|| !$ref || !$target || !$ref['scalar'] || $ref['localKey']
			|| $ref['type'] !== $target['type'] || !in_array($ref['index'], ['1', '2'], true)
			|| (($ref['modal'] || $ref['key'] !== '') && $ref['key'] !== 'guid'))
		{
			$errors[] = "Review $link. Require distinct, indexed, type-matched scalar storage and a GUID selector for internal links.";
		}
		$seen[$child][$column] = true;
	}

	foreach ($views as $name => $fields)
	{
		foreach ($fields as $column => $info)
		{
			if ($info['internal'] && !isset($seen[$name][$column]))
			{
				$errors[] = "Declare the internal selector $name.$column and its target.";
			}
		}
	}

	$custom = "$path/component-custom-admin-views.json";
	if (file_exists("$root/$custom"))
	{
		$map = record($root, $custom, 'joomla_component', $component);
		foreach (rows($map, 'addcustom_admin_views') as $row)
		{
			$id = definition($row['customadminview']);
			echo "REVIEW: trace every action in Custom Admin View $id to its writer and affected rows.\n";
		}
	}

	if ($errors)
	{
		fwrite(STDERR, implode("\n", $errors) . "\n");
		exit(1);
	}

	printf("PASS: static profile only, %d views and %d declared links. Verify completeness, targets, editors, SQL and runtime separately.\n", count($views), count($links));
}
catch (Throwable $error)
{
	fwrite(STDERR, $error->getMessage() . "\n");
	exit(2);
}
