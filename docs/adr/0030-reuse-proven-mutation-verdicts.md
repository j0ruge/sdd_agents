# ADR 0030 — Reuse proven mutation verdicts

- **Status**: accepted (—, 2026-12-11)
- **Spec**: docs/handoffs/20261211-l6a-carimbo-por-mutante/00-missao.md

## Context

ADR 0021 lets worktrees share the green catalogue stamp and the advisory
killer map. A change to tracked agent prose can invalidate an entire stamp.
Issue #340 records a catalogue run stopped after more than three hours on a
change that also touched one sensor.

## Decision

Keep the existing content stamp, catalogue census and score. When the operator
sets `SDD_MUTATION_REUSE=1` and health computes a new stamp, admit a previously observed kill only
with a matching witness and complete equivalent inputs. Apply and validate
the mutation to verify the subject of the evidence. A witness names the
original execution and is written only after passing the unsabotaged
controls. Validate its provenance, the effective sensor inputs, runner,
execution context and instrument. An uncertain equivalence requires an
execution. A survivor or an inconclusive result always requires execution.

Persist observations in the Git common directory with atomic publication.
The receipt links a Git revision and an execution identifier to the digests
of the original suite and isolated witness logs. Check both logs when reading
the receipt. The Git common directory is the same trust boundary as the
whole-catalogue stamp. An unavailable or invalid record requires execution.
Keep current controls and normal catalogue coverage. `sdd health --full`
runs every mutant and can produce fresh observations. Advisory modes keep
their scopes.

## Alternatives

- Keep the whole catalogue as the unit of reuse, as in ADR 0021. It provides
  the control run for the paired pilot.
- Use the last killer name or a shared allowlist of prose files. A name
  carries no proof, and the real catalogue reads selected prose files.
- Introduce an external dependency tracer. Start with a sensor whose
  dependencies can be verified by the existing kit.

## Consequences

The paired pilot compares verdicts per slug, wall time and executions on the
same candidate. The first profile covers the runner's entry point on Linux.
Health executes the integral catalogue by default until the pilot demonstrates
a reduction with identical decisions. Independent integration checks run at the
published head. Issue #340 tracks the deferred measurement and rollout decision.
