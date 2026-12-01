# Coefficient positivity for cubic Franel polynomials

**xxxxx119 · public-v1 · 1 December 2026**

**Archival DOI:** [10.5281/zenodo.24703522](https://doi.org/10.5281/zenodo.24703522)

[日本語README](README_JP.md) · **[日本語論文（全文）](paper/franel_q_log_convexity_ja.md)** · [日本語の再現手順](REPRODUCE_JP.md)

[English paper (PDF)](paper/franel_q_log_convexity.pdf) · [English paper (HTML)](paper/franel_q_log_convexity.html) · [LaTeX source](paper/franel_q_log_convexity.tex) · [Reproduction guide](REPRODUCE.md)

The full Japanese paper and reproduction guide were added to GitHub on 1 December 2026 after the `public-v1` release. The archival DOI above identifies the original release containing the English paper; the new translations are available in this repository.

This project proves the first assertion of Zhi-Wei Sun's Conjecture 1.1(i) in [*A family of polynomials and related congruences and series*, arXiv:2505.02767v4](https://arxiv.org/html/2505.02767v4): the cubic Franel polynomial sequence beginning at index 8 is coefficientwise q-log-convex. It also proves strict positivity of every internal coefficient of the adjacent difference and sharpness of the threshold.

The complete Lean proof has been built and checked in Windows and Linux environments using the fixed versions below. This release provides the mathematical proof, Lean sources, finite certificate data, and reproduction instructions. It does not claim journal peer review or establish literature priority by formal verification alone.

## The theorem

Define

$$
F_n(q)=\sum_{k=0}^{n}\binom nk^3q^k,\qquad
D_n(q)=F_{n-1}(q)F_{n+1}(q)-F_n(q)^2.
$$

For every natural number $n\ge9$,

$$
[q^d]D_n(q)>0\quad(1\le d<2n),\qquad
[q^d]D_n(q)=0\quad(d=0\ \text{or}\ d\ge2n).
$$

In particular, every coefficient is nonnegative. The threshold is sharp because

$$
[q^2]D_8(q)=-84.
$$

The original sequence starts at index 8, so its adjacent log-convexity inequalities have center index at least 9. The result concerns this first Franel assertion of Conjecture 1.1(i).

The main Lean statements in [Franel/Main.lean](Franel/Main.lean) are:

```lean
Franel.franel_q_log_convex (n : ℕ) (hn : 9 ≤ n) (d : ℕ) :
  0 ≤ Franel.c n d

Franel.franel_coeff_pos (n : ℕ) (hn : 9 ≤ n) (d : ℕ)
  (hd : 1 ≤ d) (h₂ : d < 2 * n) :
  0 < Franel.c n d
```

Here `Franel.c n d` is `(Franel.D n).coeff d : ℤ`, with the polynomial defined directly from `Nat.choose n k` in [Franel/Definitions.lean](Franel/Definitions.lean). The statements have no assumptions about certificate correctness or unproved auxiliary conjectures.

## Proof structure

| Range or step | Argument | Lean source |
|---|---|---|
| $1\le d\le14$, $d\le n$ | Fourteen shifted polynomial identities with positive coefficients, retaining an arbitrary parameter $n=\max(9,d)+t$ | [LowArithmetic](Franel/LowArithmetic.lean), [LowBridge](Franel/LowBridge.lean), [LowCertificates](Franel/LowCertificates.lean), [LowDegrees](Franel/LowDegrees.lean) |
| $15\le d\le n$ | A symmetric binomial kernel, two finite telescoping identities, and a positive even-power decomposition | [KernelDefs](Franel/KernelDefs.lean), [Kernel](Franel/Kernel.lean), [Certificates](Franel/Certificates.lean), [Bulk](Franel/Bulk.lean) |
| $n<d<2n$ | Coefficient symmetry with padded degree $2n$ | [Symmetry](Franel/Symmetry.lean) |
| Endpoints, higher degrees, and sharpness | Zero coefficients outside the internal range; exact calculation at $(n,d)=(8,2)$ | [Symmetry](Franel/Symmetry.lean) |
| Entire theorem | Combines every range | [Main](Franel/Main.lean), [Audit](Franel/Audit.lean) |

The certificate identities themselves are proved inside Lean. Python and JSON are used to reproduce the data; a Lean build does not trust a Python result or load the JSON as an axiom. The low-degree argument covers all admissible $n$, rather than a bounded list of numerical cases.

## Reproduce the formal proof

Install [elan](https://github.com/leanprover/elan) and Git, then run from the directory containing `lakefile.toml`:

```sh
lean --version
lake --version
lake exe cache get
lake build
lake env lean Franel/Audit.lean
```

The toolchain and all dependency commits are pinned in [lean-toolchain](lean-toolchain) and [lake-manifest.json](lake-manifest.json). The full cache command above downloads the corresponding mathlib cache; [REPRODUCE.md](REPRODUCE.md) also gives a smaller import-specific cache command.

| Component | Fixed version |
|---|---|
| Lean | 4.36.0, commit `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9` |
| mathlib | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` |

The default build target imports `Franel.Audit`, which imports the main theorem. The audit also applies the result to the original polynomial expression without the coefficient abbreviation.

Both principal theorems report:

```text
[propext, Classical.choice, Quot.sound]
```

These are standard Lean foundational axioms. The completed theorem does not depend on `sorryAx`, custom mathematical axioms, or native-evaluation axioms.

## Verification records

[verification/windows/](verification/windows/) contains the Windows verification records. [verification/linux/](verification/linux/) contains the separate Linux reproduction records.

In both environments, the main theorem and its dependencies were exported and accepted by the official Lean kernel from an empty environment. This is fresh-environment rechecking by Lean's kernel; it is not a claim that a separately implemented proof kernel was used.

The Windows checker crashed when invoked on the entire module prefix in one call. The individual checks of all 12 project modules and the export-based check succeeded. The Linux source build, axiom audit, and export-based check also succeeded. This distinction is retained in the records.

## Files and research provenance

- [paper/](paper/) contains the readable mathematical proof and its editable source.
- [Franel/](Franel/) contains the complete Lean development.
- [certificates/](certificates/) contains the exact polynomial certificate data.
- [scripts/](scripts/) contains data generators and supplementary exact-arithmetic checks.
- [PRIOR_ART.md](PRIOR_ART.md) records the dated literature and public-repository check.
- [provenance/](provenance/) records source identity and log normalization.
- [CITATION.cff](CITATION.cff) provides citation metadata.
- [AI_DISCLOSURE.md](AI_DISCLOSURE.md) describes the AI-assisted research and formalization workflow.
- [RIGHTS.md](RIGHTS.md) states the publication's rights notice.

The project preserves the distinction between proof validity, reproducibility, literature novelty, and peer review. The theorem is formally verified; priority must be assessed against the literature.

## Reference

Zhi-Wei Sun, *A family of polynomials and related congruences and series*, arXiv:2505.02767v4, 10 February 2026, Conjecture 1.1(i), first assertion. [Original paper](https://arxiv.org/abs/2505.02767v4).
