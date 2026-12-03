---
name: code-conventions
description: "Enforces code conventions and best practices for new or changed code, not throwaway prototypes."
---

Read the language reference first: [references/typescript.md](references/typescript.md), [references/rust.md](references/rust.md).

## External References
- Sync external repos to `/tmp/references/` via [scripts/references.py](scripts/references.py) (`uv run`). Read them before web search; never modify them.

## Types & Boundaries
- Parse untrusted input once at the boundary into domain/branded types (`UserId`, `Cents`). Never re-validate inside the domain or pass raw primitives where domain types exist.
- Make invalid states unrepresentable: model lifecycles with tagged sum types, match closed unions exhaustively (no catch-all), branch on nullables before calling, prefer checked assertions over casts.
- Derive types from owning schemas. Define one explicit input type per operation; no partial inputs except partial updates. Use booleans only as pure predicates; group boolean options into named objects.

## Simplicity & Errors
- Simple ≠ simplistic: prefer obvious and complete over short and clever, stdlib over custom, less code when behavior is unchanged.
- Inline single-use values and shallow/obscuring helpers. Extract only for a meaningful invariant, policy, or algorithm that improves readability at call sites.
- Never silence lint/compiler warnings; fix the design. Let dependency bugs fail honestly—don't build workarounds.
- Catch errors only to translate into the layer's typed error, preserving the cause.

## Modules & Architecture
- Dependencies point inward. Split files by reason to change, not line count. Hide complexity behind small interfaces; don't add abstraction layers for a single implementation.
- **Domain:** pure entity, parsers, predicates, transitions (no I/O, clocks, randomness, auth). Use a primitive if there are no invariants.
- **Application service:** coordinates one workflow, injects deps/clocks/randomness, calls minimal service-local ports. No HTTP/CLI/DB/SDK types.
- **Inbound adapter:** parses input, handles auth, calls service, formats output.
- **Outbound adapter:** implements one or more service ports; reuse before creating; no forwarding-only adapters or 1-repo-per-table.
- **Composition root:** parses config at startup (fail fast), wires deps, manages resource lifecycles.
- Keep module load side-effect-free; no mutable singletons or hidden globals. Put the happy path at the top, helpers below.

## Secrets, Style & Logging
- Wrap secrets in opaque redacted types at the boundary; unwrap only at outbound calls. Never log secrets—log only safe IDs, tags, and operation names.
- Enable strict compiler checks (warnings as errors), default to immutable data, rely on inference unless ambiguous, explicit imports/exports only (no wildcards), prefer plain constructs over macros, avoid generic `utils`/`helpers`/`common` files.
- Emit one wide structured event per request at the end (IDs, op, duration, outcome, error, flags). Tail-sample by outcome: keep all errors and slow requests, sample the happy path.

## Comments & Tests
- Allowed comments: `// SAFETY:` invariants and spec/RFC URL citations (with optional 1-line deviation note). No prose, narrative, workaround, or vacuous comments; put hard-to-reverse trade-offs in `docs/adr/NNNN-slug.md`.
- Write tests only when asked. Test public boundaries with concrete inputs and exact visible outputs. Never add test-only constructors, modes, exports, or ports to production code; use real deps or fakes at existing ports.
- Delete mock-only, truthy-only, or constant-restating tests. Undefined check: stub imports to `undefined` and drop any test that stays green.
