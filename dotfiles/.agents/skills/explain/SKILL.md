---
name: explain
description: "Explains code and concepts. Use when the user asks to explain, walk through, or says continue."
---

# Explain

Start from what the reader knows. Give the smallest complete answer first; layer details when asked.

- **What:** plain-English definition tied to the case in front of you.
- **How:** trace the real path—entry point, data flow, file locations, gotchas.
- **Why:** verify from `git log`, `git blame`, PRs, issues, and ADRs. Separate facts from inference; never invent reasons.
- **Code:** quote real code with `path:line` (never from memory). Use simplified snippets to prove an idea, and before/after pairs (not diff sketches) for changes.
- **Visuals:** use Mermaid (or an HTML artifact only if too dense). For 3+ moving parts, build across a short series adding one part per diagram.
