# Replace a generated administrator PHP class with a Power

Use an administrator Power when the required deliverable is a component PHP class. JCB's namespace template can add a new class under `admin/src` or replace an existing generated class at the exact same path. This is maintained JCB source compiled into the installer, not a patch to installed files or a Joomla template override.

## Choose the native owner first

- For form fields, tabs, required rules, navigation and other behaviour expressible in JCB, change the owning [Admin View or Field](../../packages/models/admin-views.md). For a field constraint use [native Field validation](../../packages/workflows/field-validation.md). A class replacement is not the way to add a validation rule.
- If the requirement genuinely needs a different generated administrator class, identify that class and preserve the Joomla contract its consumers expect.
- For a raw `admin/tmpl/<view>/edit.php` or `admin/layouts/...` file, this namespace route is **not** a raw file override. An `HtmlView` class and the layout PHP file it renders are different artifacts. Use supported view/layout authoring for the presentation change; if an exact raw replacement is still required, verify a native file mechanism for that build before proposing it. Keep installed files, generated output and installer hooks out of the solution.

## Author and include the replacement

1. **Compile a baseline.** Identify the exact package-relative file, full PHP namespace and declaration, owning JCB record, caller, base class/interfaces, constructor, public methods and side effects the caller requires. A class replacing a controller or view must preserve its relevant access, routing, rendering and lifecycle behavior. Decide what the replacement owns before creating a Power.
2. **Set the Power declaration and destination.** In **Powers → New → Code** select the matching **Type of Power**, set **Name** to the exact filename stem and set **Namespace** using the portable component prefix plus a dotted suffix. Supply inheritance, interface selections, imports/Class Header Code and main class body in their own fields. JCB emits the namespace and outer declaration. An existing class at the destination makes this a full replacement, not a method merge.

   | Target artifact | Portable Power namespace | Result |
   | --- | --- | --- |
   | `admin/src/View/Country/HtmlView.php` | `[[[NamespacePrefix]]]\Component\[[[ComponentNamespace]]]\Administrator\View.Country.HtmlView` | Maps to the administrator `HtmlView` class path; validate this view and its caller independently. |
   | `admin/src/Rule/InventorycodeRule.php` | `[[[NamespacePrefix]]]\Component\[[[ComponentNamespace]]]\Administrator\Rule.InventorycodeRule` | Exact same-path class replacement verified in the disposable exercise below. |
   | Raw `admin/tmpl/country/edit.php` | No equivalent through this class namespace mapper | The tested `...\Administrator\tmpl.country.Edit` produced a class at `admin/src/tmpl/country/Edit.php`, not a view template. |

3. **Make the Power reachable.** Save it and keep its GUID and dependencies in the component's source graph. Reference its SPK in a relevant JCB code field or select it as a dependency of a Power already consumed by the component (see [Power dependencies](../specification.md#dependency-graph-and-lookup)). If the caller is generated and already uses the original class name, use a supported inclusion path that loads the replacement without changing the caller's public class contract. A saved or published Power is not automatically included in every component. Confirm the compiler's effective **Add Powers** switch is enabled.
4. **Prove the winner.** Compile and inspect the installer: there must be one intended PHP class at the exact administrator path, with the expected namespace, declaration and body. Check related generated layouts and the installed caller. Test expected behavior and any access or lifecycle cases touched by the replacement. Recompile from the saved definitions and repeat after reinstall or upgrade; a successful compile without proof of the installed behavior is not enough.
5. **Deliver maintainable source.** Include the Power, its dependency link and the reason for replacement in the editable source. Keep the baseline so the team can review changes to the generated contract on later JCB/Joomla versions. If the target does not match, correct the JCB records and regenerate.

## Tested boundary

**Playground, 2026-12-05:** JCB 6.2.1, Joomla 6.2.2, PHP 8.4.28, Demo J6. The baseline generated form rule allowed `INV-1234`. As a disposable collision probe only, an administrator Power targeted the generated rule's class path and changed the accepted prefix to `POW-`. The compiler resolved its SPK from a temporary native authoring reference. After compiling and installing, the unchanged Country form saved `POW-1234` and rejected `INV-1234`; a second compile/install saved and persisted `POW-4321`. The separate layout-placement probe was observed at `administrator/components/com_demo/src/tmpl/country/Edit.php` in the installed file tree. The Country edit form still rendered. These results verify a generated class collision and the raw-layout boundary, not every class, template or compiler version. The test-only reference and replacement do not belong in production validation.

Source: [Power namespace resolver](https://github.com/joomengine/Joomla-Component-Builder/blob/beb33d8c7d5749ebb9e6b912aaeb9460caf9e4fd/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Compiler/Power.php#L460-L608) and [Power file writer](https://github.com/joomengine/Joomla-Component-Builder/blob/beb33d8c7d5749ebb9e6b912aaeb9460caf9e4fd/libraries/vendor_jcb/VDM.Joomla/src/Componentbuilder/Compiler/Power/Structure.php#L217-L258).
