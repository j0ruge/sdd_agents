# ADR 0034 — Codex phase models and efforts come from the config

- **Status**: accepted (—, 2026-12-16)
- **Spec**: TBD
- **Amends**: 0026, the model and effort of each Codex phase.

## Context

ADR 0026 chose Sol at medium effort for EXEC and Sol at extra-high effort for QA and REVIEW.
The runner wrote those choices into `phase_model` and `phase_effort`. Only the EXEC model could
change, through `CODEX_PHASE_MODEL`. A target that needed another model or effort for a phase had
to edit the kit. The planner relay had the same limit until `CODEX_PLAN_MODEL` and
`CODEX_PLAN_EFFORT`.

## Decision

Read the model and effort of every Codex phase that opens a session from `.sdd/config.sh`.
`CODEX_MODEL_QA`, `CODEX_MODEL_REVIEW`, `CODEX_MODEL_DOCS` and `CODEX_MODEL_TICKET` default to
`gpt-6.2-sol`. `CODEX_EFFORT_EXEC`, `CODEX_EFFORT_DOCS` and `CODEX_EFFORT_TICKET` default to
`medium`, and `CODEX_EFFORT_QA` and `CODEX_EFFORT_REVIEW` default to `xhigh`. The defaults keep
ADR 0026's choices. `CODEX_PHASE_MODEL` stays the EXEC model and must still match the signed
`exec_model`. A phase without its own key, such as PR, uses the EXEC keys.

Under `PHASE_ENGINE=codex`, the runner refuses any of these keys that is not a literal Codex id
before a session opens. The worker's own Codex review rounds use `CODEX_MODEL_REVIEW` and
`CODEX_EFFORT_REVIEW`.

## Consequences

A target changes a Codex phase without editing the kit. The signed delegation still binds only the
EXEC model. The other phase keys are not part of the signed terms. Each phase model is priced from
the table in `bin/sdd-codex`. A model missing from that table reports an unknown cost, which the
signed unknown-cost exception already covers.
