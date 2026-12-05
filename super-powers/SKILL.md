---
name: super-powers
description: "Create, extend, maintain, debug and validate JCB PHP Super Power repositories, including settings.json, code.power, GUIDs, indexes, portable namespaces and dependencies. Use for reusable JCB classes, interfaces, traits, shared contracts and Power import or compilation failures. Do not use as the contract for Joomla Powers, Field Types, Snippets or package records."
---

# Work with JCB Super Powers

Use the [latest JCB version policy](../standards/version-policy.md). Resolve the current production release for production-target work and inspect its Power contracts; historical source hashes do not pin the running compiler.

Use this entrypoint within the complete `joomengine-jcb` checkout; retain its shared parent resources. Follow [skill loading](../standards/skill-loading.md) and [AGENTS.md](../AGENTS.md). Read [scope and applicability](README.md), then load only the task-relevant references below.

Record the target repository and branch, requested behaviour, existing identity or new-item decision, supported JCB/Joomla/PHP versions, and authorized dependency sources. Inspect the affected source and [specification](specification.md) before editing. Use [sources.md](sources.md) to verify implementation-dependent claims at the target revision.

| Task | Load and follow |
| --- | --- |
| Add application algorithms, integrations or services to a JCB extension | [Customize an extension](workflows/customize-extension.md): JPK/SPK choice, Administrator/Site/library placement, constructor injection, real callers and regeneration |
| Intentionally replace a generated administrator class | [Administrator Power replacement](workflows/replace-administrator-class.md): same-path contract, compile inclusion and class versus layout boundary |
| Choose a shipped Data API for an operation | [JCB Data method reference](workflows/read-jcb-data.md): method traces, contracts and write semantics |
| Scaffold and reuse a service through a real model and view | [Design a service](workflows/design-a-service.md): Save-time constructor scaffold, shared Joomla container, owner map and installed assertions |
| Discover a maintained core mirror or recover public source access | [Shared repository network](../standards/repository-network.md) |
| Start an empty repository | [Create a repository](workflows/create-repository.md) |
| Add a class, interface or trait | [Create a Power](workflows/create-power.md) and affected [settings fields](settings-reference.md) |
| Fix, extend, debug or improve performance | [Maintain and debug](workflows/maintain-and-debug.md) |
| Change a public interface or foundation | [Evolve shared contracts](workflows/evolve-shared-contracts.md) |
| Select dependencies or decide between reuse and new code | [Reuse and dependencies](reuse-and-dependencies.md) |
| Import, compile and exercise the result | [Validation and integration](workflows/validate-and-integrate.md) |

Preserve these boundaries:

- Edit `settings.json` and the raw declaration body in `code.power`; keep the index and derived `code.php` consistent. A complete PHP file is not a raw Power body, and an empty body can be valid.
- Preserve an existing GUID. Allocate a distinct new UUIDv4 through `tools/new-power-guid.sh` using a current complete catalogue and all local unpublished additions; follow the creation workflow rather than copying fixture IDs.
- Keep portable placeholders and documented null/empty/sentinel values. Do not replace a portable namespace with one observed in a single compiled component.
- For new or materially changed Power classes, follow the [required class architecture](workflows/design-a-service.md#required-class-architecture-for-custom-powers). Use the shipped JCB Data family as a design reference, not a required dependency. Map each class to a responsibility, namespace and compiled folder before authoring, then verify the entire changed class family.
- Keep domain behaviour in cohesive PHP Powers and connect it through the owning JCB model. Select compiled placement through the documented namespace template; neither including a class nor importing a provider registers its services. Use [Joomla Powers](../joomla-powers/SKILL.md) for existing Joomla type mappings.
- Research Joomla first, then the central `joomengine/super-powers` foundation, then specialist repositories. Preserve ordered resolution and shadowed provenance; a catalogue membership check is not full dependency compatibility or closure.

Run commands from the checkout root using [tools/README.md](../tools/README.md). Validate the complete candidate with `tools/validate-power-repository.sh`, using the actual repository and catalogue paths. Resolve failures or report the specific unsupported transformation; inspect explicitly skipped PHP checks. Load another model's skill only when an actual dependency or consumer requires it.

For executable changes, follow [Playground setup](../testing/playground/README.md) and the module's integration workflow: verify persisted import/refresh, a real consuming reference and caller, generated output, installation and runtime behaviour. Return durable fixes from generated files to authoritative source and rebuild.

Finish with a reviewable source/index/representation diff, the GUID decision and dependency provenance, tested revisions and versions, exact static and integration results, and remaining limits. Consult [verification.md](verification.md) for historical evidence; do not count an earlier import as acceptance of this change. If these instructions prevent the requested outcome or require an undocumented workaround, report the gap through the [Skills feedback workflow](../testing/reporting-issues.md) and continue supported recovery. Upstream JCB issue submission follows the separate human-led procedure there.
