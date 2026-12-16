# ADR 0032 — Apply an operator-authorized MCP selection per hat

- **Status**: accepted (—, 2026-12-16)
- **Spec**: docs/handoffs/20261216-l6h-mcp-do-chapeu/00-missao.md

## Context

The runner already reads MCP server names from each hat. It rejects a
nonempty declaration because selecting a backend configuration was
unimplemented. Some installations need a local server during a phase.
The kit must preserve the boundary around servers that a hat does not
declare.

## Decision

Take the authorization catalog from the operator's launch environment.
`SDD_MCP_CONFIG` points to an absolute JSON file outside the target
checkout. The catalog uses `mcpServers` and defines local STDIO
executables with absolute commands, optional string argument lists
and optional names of exported environment variables. Treat those
executables, arguments and names as operator-trusted input.

Each hat declares the names it needs. Resolve the catalog, validate the
requested entries and give the backend only that selection. A missing
or invalid requested definition stops a launch before the session.
An empty declaration selects no servers and needs no catalog. The
distributed executor requires explicit opt-in.

Claude applies the selection with its strict MCP configuration. Codex
applies it in both a fresh session and a resume under its existing
configuration controls. Recompute authorization before each paid
attempt and at a close that opens a Claude session. Preserve the
existing Codex close capability boundary.

Claude's initialization event reports an observed inventory. Codex's
configuration and observed MCP calls supply different witnesses. In
both paths, evidence of an undeclared call fails the phase. Diagnostics
identify the relevant server and failure. The Codex adapter
passes the server arguments through its launch environment and forwards
the configured environment variable names to the server. The two harnesses
launch the STDIO process with the operator's arguments. Put credentials
in exported variables.

## Alternatives

- Import the operator's configured servers automatically. This exposes
  unrelated definitions to the phase.
- Keep a separate authorization catalog per backend. This duplicates
  the operator's decision and lets the two definitions diverge.
- Put `rea` in the distributed executor. This creates a startup
  requirement for projects that use no MCP.

## Consequences

Installations opt in by editing the relevant hat and choosing an
external catalog. The two backends share one authorization contract.
Integration tests use an inert local server and controlled model
endpoints. This delivery supports STDIO definitions.
