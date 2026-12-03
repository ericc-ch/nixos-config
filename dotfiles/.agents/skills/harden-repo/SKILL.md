---
name: harden-repo
description: "Proposes repo-setup fixes after a hard session (slow search, repeated catchable mistakes, missing access). Skip smooth sessions and code verdicts (`code-review`)."
---

# Harden repo

Fix the repo setup after one hard session—not the code. Propose only; build only what the user picks.

## Enforcement ladder (fix at the highest level that works; a class counts after 2 occurrences)
1. **Architecture (`improve-codebase`):** remove the wrong path.
2. **Types:** make the bad state impossible to write.
3. **Check whose error names the fix:** lint, typecheck, pre-commit, or CI rule.
4. **Test:** fails when the behavior breaks.
5. **Words (`AGENTS.md`, `CODING_STANDARDS.md`):** last resort, judgement calls only.

## Process
1. Read the current session fully; state what it was about.
2. Extract hard moments backed by a quote or tool count; drop untraceable ones and sort by harm.
3. Propose fixes and wait. Build only picked items, proving each new check fails on old code and passes on fixed code.

## Where fixes go
- Slow file/fact lookup → pointer in `AGENTS.md` (keep `AGENTS.md` to pointers + a rule/enforcement table; keep standards in `CODING_STANDARDS.md`).
- Tool-catchable mistake → automated check (wire existing checks in; report if basic pre-commit + CI is missing).
- Missing runtime facts → dev log on disk or read-only access.
- Noisy check or dead lines → delete them.

## Finish
Report proposed fixes, built fixes with proof, and skipped moments (1-line reason each).
