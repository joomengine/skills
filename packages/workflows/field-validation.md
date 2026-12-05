# Validate input on the Field

**Put a field constraint in the Field definition.** Start with the standard Joomla/JCB Field Type, use `required` for presence, and bind a suitable server-side rule through `validate`. Use a Joomla core rule if it already expresses the requirement (for example, `email` on an email field). Add a reusable JCB Validation Rule when the field has a project-specific constraint. The generated Joomla form save path should enforce it without a second check in a controller, a model hook or JavaScript.

`filter` and `validate` are separate: filtering prepares the submitted value; validation decides if that value is acceptable. Choose the filter deliberately and test the value the rule receives. Input type, CSS classes and browser feedback are useful for editing but do not establish server validation. Authorization and write invariants that also apply to imports, APIs or jobs belong to the shared operation that owns those writes; a Joomla form rule only runs where that form is validated.

## Create and bind a reusable rule

1. In JCB open **Validation Rules → New → Extends FormRule**. Set **Name** to a unique lowercase rule name with no spaces, such as `inventorycode`, and add a **Short Description**. Reuse a suitable existing rule rather than duplicating it. The **Existing Validation Rules** selector is for adapting a specimen; the new rule is selected on the Field by name.
2. In **PHP (class methods)** enter only the methods or properties, without `<?php`, a namespace or an outer class declaration. JCB provides the Joomla `FormRule` wrapper. Save the rule.
3. Open the concrete **Field → Set Properties**. In the property rows, add or select **validate**, then set its **Value** to `inventorycode` (not a class name, GUID, or `validate="…"` snippet). If the property is not exposed by that Field Type, inspect the native type's property definitions before editing them. Set **Message** to `Use inventory code format INV-1234.` and set **required** explicitly for the form's intended blank policy. Save and reopen the Field; make sure it is attached to the intended view.
4. Compile and inspect both the generated form XML (`validate="inventorycode"`, `required` and the message) and `admin/src/Rule/InventorycodeRule.php` in the Joomla 6 build. Confirm that the form resolves the administrator Rule namespace. A custom rule travels with the Field as a named dependency. When moving a blueprint, check that the target JCB can resolve that name to the intended [Validation Rule record](../reference/validation_rule.md) before compilation.

### Worked inventory-code rule

Accept `INV-` followed by exactly four ASCII digits. This example permits a blank when the Field is configured with `required="false"`; keep the Field's `required` property authoritative for presence.

```php
/**
 * Validate an inventory code.
 *
 * @param   \SimpleXMLElement            $element  The Field definition.
 * @param   mixed                        $value    The filtered value to validate.
 * @param   ?string                      $group    The Field group.
 * @param   ?\Joomla\Registry\Registry   $input    The submitted form data.
 * @param   ?\Joomla\CMS\Form\Form       $form     The parent form.
 *
 * @return  bool  Whether the value is valid.
 * @since   1.0.0
 */
public function test(\SimpleXMLElement $element, $value, $group = null, ?\Joomla\Registry\Registry $input = null, ?\Joomla\CMS\Form\Form $form = null)
{
    if ($value === '' || $value === null)
    {
        return (string) $element['required'] !== 'true';
    }

    return is_string($value) && preg_match('/\AINV-[0-9]{4}\z/', $value) === 1;
}
```

## Check the installed form

- Submit valid input through Joomla's normal Save action, then reopen and verify the stored value.
- Submit an invalid value that reaches the server and confirm the Field message appears. Reopen the record and verify the rejected value did not replace the stored value.
- Test a blank under the declared optional or required policy. Where relevant, test boundary values such as `0`, leading zeros, whitespace, and changes made by the configured filter. Exercise a separate frontend edit form if that form also consumes the Field.

**Playground evidence (2026-12-05):** JCB 6.2.1, Joomla 6.2.2, PHP 8.4.28. In a disposable Demo J6 build, the rule was authored in the GUI and bound to an existing optional text Field for the test. JCB compiled and Joomla installed the component. Normal administrator Save rejected `not-a-code` with the configured message; `INV-1234` and an empty value both saved and were confirmed after reopening. This was an administrator edit-form test, not evidence for a required blank or a different write path.

Source: [JCB rule lookup](https://github.com/joomengine/Joomla-Component-Builder/blob/beb33d8c7d5749ebb9e6b912aaeb9460caf9e4fd/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Compiler/Field/Rule.php), [Joomla 6 rule template](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/admin/compiler/joomla_6/FORM_RULE.php), and [Joomla 6 compiler destinations](https://github.com/joomengine/Joomla-Component-Builder/blob/bda95f45b2d07d75c33da7f15b25c9ccf86af38d/admin/compiler/joomla_6/settings.json).
