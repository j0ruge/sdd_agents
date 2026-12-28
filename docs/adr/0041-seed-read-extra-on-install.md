# ADR 0041 — The first install seeds `READ_EXTRA` with what the preflight would ask for

- **Status**: accepted (—, 2026-12-28)
- **Spec**: docs/handoffs/20261228-l7f-install-e-marca-aplicada-da-docs/00-missao.md
- **Amends**: 0019 §2, only in who writes the first value. The key still belongs to the project.

## Context

- `sdd install` writes `READ_EXTRA=""`. `sdd preflight` then finds each skill the phases use and
  names the exact entry to add, and someone copies it by hand.
- Until that happens, REVIEW cannot read the references of its own skill. It happened in a real
  target on 2026-11-18, and the kit was installed that way again in another one on 2026-11-23.

## Decision

1. When `sdd install` creates `.sdd/config.sh`, it writes the entries the preflight search resolves
   for the phases that starter enables, through the same function. There is no second search.
2. Only entries that pass `read_extra_dir_ok` are written, each once, with `$HOME` literal
   for a path under it and the absolute path otherwise.
   When a plugin directory resolves elsewhere, automatic authorization is limited to the installed
   skill directory. A redirect to an ancestor of the cache entry or a further redirect in the path
   to the skill leaves the authorization pending.
3. The install prints what it allowed and warns about each skill it could not find or allow.
4. An existing configuration is never rewritten, with `--force` too. A later install grants nothing.
5. The rules stay read-only and literal, and the key keeps its empty default when it is absent.

## Alternatives refused

- **Write the entries as comments.** Someone still has to act by hand, which is the defect.
- **Allow the whole plugin cache.** It opens skills no phase uses.
- **Resolve the directories during each run.** A permission would change with no diff to read.

## Consequences

- A new target starts with read access to those skill directories, visible in its first config diff.
- The entries come from the machine that installs. On another machine a missing directory is a
  preflight warning, as today.
- Reverting this change leaves the configurations already written as they are.
