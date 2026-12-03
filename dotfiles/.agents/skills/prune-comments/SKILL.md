---
name: prune-comments
description: "Audits and removes code comments, keeping only SAFETY invariants and spec URL citations."
---

# Prune comments

Code explains *how*; types, tests, git history, and ADRs explain *why*.

## Allowed comments
1. `// SAFETY: <why the unsafe block is sound>`
2. Spec/RFC URL (`// https://...` or `/// <https://...>`) with optional 1-line deviation note. Verify the URL and strip surrounding prose.

Remove all other `//`, `///`, `//!`, and `/* */` comments.

## Classify & act
- **Tautology → Delete:** restates types, names, or flow (`# Errors`/`# Panics` boilerplate, step markers).
- **Stale → Delete:** describes old/removed code; delete verified dead paths too.
- **Excuse → Delete + fix or file issue:** explains a hack or workaround.
- **Decision Record → Move to `docs/adr/NNNN-slug.md` (title + 1–3 sentences: context, decision, why), then delete:** only if hard to reverse, surprising without context, and a real trade-off.

## Verify
Run compiler, tests, and comment lint; ensure no broken intra-doc links or syntax errors remain.
