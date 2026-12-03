---
name: improve-codebase
description: "Surveys the codebase for architectural problems and plans refactors. Use when improving architecture or when change feels expensive. Skip small mechanical cleanups."
---

# Improve Codebase

Survey for structural problems, propose candidates, then run `grilling` on the picked one.

## Stance
- Aim for the cleanest design, not the smallest diff: moving, splitting, merging, deleting, and rewriting are expected. Simple ≠ simplistic.
- Judge the whole system (boundaries, data flow, dependency direction, duplicate concepts); best practice beats local convention. Keep behavior unchanged unless planned.
- Read `../../references/codebase-design.md` before sketching shapes and use its vocabulary.

## Steps
1. **Scope:** user's area, else `git log --oneline` hot spots; widen to the surrounding system.
2. **Survey:** look for friction (module bouncing, shallow interfaces, test-only helpers, seam leaks, hard-to-test surfaces). Apply the deletion test.
3. **Report:** for each candidate list files, concrete cost/breakage, plain fix, test impact, and strength (`Strong`, `Worth exploring`, `Speculative`). Recommend one top pick (favor removing concepts). No interfaces yet; ask which to explore.
4. **Grill:** sketch two distinct shapes using `codebase-design.md` terms, deletion test, and red flags. Prefer deeper interfaces where the obvious next move is right.
5. **Execute:** small check-passing steps (limiting risk, not scope), verifying unchanged behavior each step. If workarounds or casts repeat, restart smaller. Record decisions in the commit.
