---
name: code-review
description: "Reviews diffs for standards and spec compliance. Pairs with `improve-codebase` for structural passes. Use before commit/PR or for diff audits."
---

# Code review

Review `git diff <ref>...HEAD` (merge-base) and `git log <ref>..HEAD --oneline`. Ask for scope if omitted; verify the ref resolves and the diff is non-empty.

Evaluate two axes **separately** (if you wrote the code, run one parallel subagent per axis; otherwise review directly):
- **Standards:** repo rules (`CODING_STANDARDS.md`, `CONTRIBUTING.md`), `code-conventions`, and smells below. Skip what tooling already enforces.
- **Spec:** matches the issue/PR/spec (from commit refs, user path, `docs/`, `specs/`, `.scratch/`) and nothing more. If none exists, skip this axis and say so.

## Smell baseline (judgement calls; repo rules override)
Mysterious names, duplicated logic, feature envy, data clumps, primitive obsession, repeated switches, shotgun surgery, divergent change, speculative generality, message chains, middle man, refused bequest.

## Rules
- Check edge cases, silent failures, perf traps, security flaws, bad abstractions, bloat, and vacuous comments.
- Do not flag size alone—flag added concepts or hidden behavior.
- Tag every finding with one equal-weight `Kind`: `bug`, `security`, `architecture`, `clarity`, `test`, `ui`, `comment`, etc.

## Report
Use `## Standards` and `## Spec` headings without merging or reranking. End with one line per axis: count + worst issue.
