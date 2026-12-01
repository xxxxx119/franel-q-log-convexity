# AI-assisted research and formalization

**Public author: xxxxx119**

This project was developed through an AI-assisted workflow. The human author selected the research objective, directed the iterations and comparisons, and authorized publication.

- **ChatGPT** assisted with the mathematical proof, the finite polynomial certificates, exact-arithmetic checks, manuscript preparation, and a separate Linux reproduction of the formal verification.
- **Codex** implemented the complete Lean 4 formalization and ran the Windows build, axiom audit, and proof rechecking.
- Further AI-assisted reading compared the formal definitions and theorem statements with the intended mathematical problem and inspected the source for incomplete or altered statements.

The formal development is supplied so that readers can reproduce the checks without relying on the narrative judgments of any AI system. Its main theorems depend only on `propext`, `Classical.choice`, and `Quot.sound`. Exact-arithmetic experiments supported the research process; the theorem over all admissible natural numbers is established by the Lean proof.

The manuscript is a preprint. AI-assisted source review and successful machine checking are not presented as expert peer review. The project does not infer literature priority from formal verification alone.
