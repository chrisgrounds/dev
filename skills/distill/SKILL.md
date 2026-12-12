---
name: distill
description: >-
  Review a codebase, crate, or module to right-size abstractions and reduce overall line count.
  Guided by "software is a liability" and Haskell-style economy of expression: algebraic types,
  parametricity, small composable combinators, and deleting code that does not pull its weight.
  Use when asked to "/distill", review abstractions, cut line count, or slim down a codebase.
argument-hint: [<path-or-module>]
---

# Distill

Software is a liability. Review the target codebase with the spirit of Haskell: write small amounts of code that do tremendous amounts of good. Aim for right-sized abstractions — neither under-abstracted copy-paste nor over-abstracted ceremony — and maximum net line-count reduction without sacrificing clarity.

## Steps

1. **Measure the footprint.** Count files, production LOC, and test LOC across the target (default: current workspace or the path/module given in arguments) to identify where the weight actually sits.
2. **Read the code thoroughly.** For large scopes, audit each layer or subsystem in parallel so nothing is skimmed. Ground every finding in verified `file:line` references.
3. **Evaluate through five lenses:**
   - **Delete before abstracting.** Dead code, unused helpers, redundant passes, and bulky static data checked in as verbose code literals that can be derived or compacted.
   - **Make illegal states unrepresentable ("parse, don't validate").** Replace `Option`-bag products, empty-able collections, stringly-typed IDs, predicate-then-unwrap patterns, and `Option`-isomorphic wrapper types with tight sum types and non-empty invariants so defensive plumbing evaporates.
   - **Extract small, orthogonal combinators.** Spot imperative patterns repeated across the codebase (async mutation/retry state machines, HTTP/RPC plumbing, form/dialog/table builders, resource loaders) where a small, composable helper cuts hundreds of lines.
   - **Use parametricity over copy-paste.** Collapse twin pages, mirrored DTOs, duplicated pipelines, and near-identical services by parameterizing over the small parts that actually differ.
   - **Prune over-abstractions & fix boundaries.** Flag single-use "shared" modules, trivial pass-through wrappers, micro-files that do not earn a module, and inverted dependencies.
4. **Surface real bugs exposed by duplication.** Divergent copies of the same rule, wasted double work, missing guards, or platform-specific gaps often hide inside duplicated code — call them out explicitly.

## Output

Produce a concise, actionable review (do not modify code unless asked):

- **Footprint breakdown:** files, prod LOC, test LOC, and largest hotspots.
- **Prioritized findings:** grouped by theme, citing exact `file:line` references, concrete before/after sketches for the highest-leverage abstractions, and honest de-duplicated LOC reduction estimates.
- **Phased plan:** ordered by ROI and risk (zero-risk deletions and bug fixes first, deeper structural consolidations later).
- **Decisions:** end with 2–3 concrete design choices or starting points for the user.
