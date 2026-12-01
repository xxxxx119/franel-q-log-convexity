# public-v1 — 1 December 2026

This release proves the coefficientwise q-log-convexity of the cubic Franel polynomial sequence starting at index 8, the first assertion of Sun's Conjecture 1.1(i). It proves strict positivity for every internal coefficient of the adjacent difference with center index at least 9, zeros at and beyond the boundary, and the sharpness example `[q^2]D_8(q) = -84`.

The complete proof is formalized in Lean 4.36.0 with mathlib pinned to `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. The release includes the readable paper, all Lean sources, exact certificate data, regeneration scripts, fixed dependency manifests, and Windows/Linux verification records.

Both main theorems report only `[propext, Classical.choice, Quot.sound]`. Separate Windows and Linux exports were accepted by the official Lean kernel from an empty environment. This is not a claim of external journal peer review or of an independently implemented proof kernel.

Public author: **xxxxx119**. No institutional affiliation is asserted. The existing rights policy is retained; this release does not add a license grant for the original materials. AI assistance is described in `AI_DISCLOSURE.md`.

See `REPRODUCE.md` for the build and proof-rechecking commands, `PRIOR_ART.md` for the dated novelty search and its limits, and `provenance/` for source identity.

Archival DOI: [10.5281/zenodo.24703522](https://doi.org/10.5281/zenodo.24703522).
