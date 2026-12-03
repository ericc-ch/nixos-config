---
name: grilling
description: "Interviews the user in rounds to resolve design decisions before coding. Use when requirements are fuzzy, before coding, or when asked to grill me."
---

# Grilling

Resolve every design decision before coding so nothing is assumed.

- **Facts vs. choices:** look up facts yourself (code, commands, search; run a subagent without blocking if needed). Ask the user only for choices.
- **Module shape:** read `../../references/codebase-design.md` and frame questions around depth, seam placement, and what the interface hides.
- **Frontier rounds:** map decisions as a dependency tree. Ask the entire unsettled frontier in one round; defer dependent questions to the next round.
- Format each question with a recommendation (`Yes` accepts it):
  ```text
  ❓ Q1 - <Title>: <Question and trade-offs>
  ➡️ Recommended: <Pick and why>
  ```
- Repeat until the frontier is empty. Do not code until the user approves the plan.
