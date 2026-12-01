# Reproducing the Franel formal proof

[日本語の再現手順](REPRODUCE_JP.md) · [English README](README.md) · [日本語論文（全文）](paper/franel_q_log_convexity_ja.md)

Run these commands from the directory containing `lakefile.toml`. The Lean proof is self-contained apart from the pinned Lean/mathlib dependencies. Python is not needed to build the formal proof.

## 1. Fixed environment

Install [elan](https://github.com/leanprover/elan) and Git. The project selects its Lean version through [lean-toolchain](lean-toolchain).

| Component | Fixed identifier |
|---|---|
| Lean | `leanprover/lean4:v4.36.0` |
| Lean commit | `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9` |
| mathlib commit | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` |
| Remaining packages | Exact revisions in [lake-manifest.json](lake-manifest.json) |

The original checks used Windows x86_64 and a separate Linux x86_64 environment. Keep the toolchain and dependency manifest unchanged when reproducing this release.

## 2. Build and inspect the theorem

```sh
lean --version
lake --version
lake exe cache get
lake build
lake env lean Franel/Audit.lean
```

The cache command retrieves prebuilt dependency artifacts. The Franel sources are built locally. The default target `Franel` imports `Franel.Audit`, which imports `Franel.Main`, so these are included in the build.

To fetch only the mathematical imports used by this project and their transitive dependencies, replace the full cache command with this single-line command:

```sh
lake exe cache get Mathlib.Algebra.BigOperators.Intervals Mathlib.Algebra.BigOperators.NatAntidiagonal Mathlib.Algebra.Order.BigOperators.Group.Finset Mathlib.Algebra.Order.Ring.Int Mathlib.Algebra.Polynomial.Coeff Mathlib.Algebra.Polynomial.Eval.Coeff Mathlib.Algebra.Polynomial.Eval.Defs Mathlib.Algebra.Polynomial.Reverse Mathlib.Data.Nat.Choose.Basic Mathlib.Data.Rat.Cast.Order Mathlib.Tactic.IntervalCases Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum Mathlib.Tactic.Positivity Mathlib.Tactic.Ring
```

The audit prints the theorem types and their axiom dependencies. The two main theorems should have the types

```lean
Franel.franel_q_log_convex (n : ℕ) (hn : 9 ≤ n) (d : ℕ) :
  0 ≤ Franel.c n d

Franel.franel_coeff_pos (n : ℕ) (hn : 9 ≤ n) (d : ℕ)
  (hd : 1 ≤ d) (h₂ : d < 2 * n) :
  0 < Franel.c n d
```

and report only

```text
[propext, Classical.choice, Quot.sound]
```

as axioms. The audit also checks the boundary theorems and the exact counterexample `Franel.c_eight_two : Franel.c 8 2 = -84`.

## 3. Recheck the exported proof

After a successful build, the pinned Lean distribution provides `leanexport` and `leanchecker`. Export the seven principal declarations and their dependencies:

```sh
lake env leanexport Franel.Audit -- Franel.franel_q_log_convex Franel.franel_coeff_pos Franel.c_top Franel.c_zero Franel.c_above Franel.c_symmetric Franel.c_eight_two > franel-theorems.ndjson
lake env leanchecker --from-export franel-theorems.ndjson
```

Use a shell that preserves UTF-8 when redirecting output, such as a POSIX shell or PowerShell 7.

Successful rechecking reports:

```text
Lean default kernel accepts the solution
```

The Windows and Linux runs produced an export of 99,046,861 bytes. The export can be regenerated and is not required as a committed repository artifact.

This step replays the declarations through the official Lean kernel from an empty environment. It is a separate check of the exported proof, not a claim of validation by a separately implemented kernel. Check the axiom output in step 2 as well: accepting an export alone does not establish an axiom whitelist.

### Windows module checks

The recorded Windows run of `lake env leanchecker -v Franel` terminated abnormally. Checking all 12 project modules individually and checking the export both succeeded. The individual PowerShell checks can be reproduced with:

```powershell
$env:LEAN_NUM_THREADS = '1'
foreach ($file in (Get-ChildItem Franel -Filter '*.lean' | Sort-Object Name)) {
    lake env leanchecker -v ("Franel." + $file.BaseName)
    if ($LASTEXITCODE -ne 0) { throw $file.Name }
}
```

The supplied records retain both the abnormal batch result and the successful checks; the batch failure is not reported as a success.

## 4. Regenerate the finite certificate sources (optional)

The standard Lean build uses the explicit data already present in `Franel/Certificates.lean` and `Franel/LowCertificates.lean`. Both the data identities and the sign conditions are proved in Lean.

To reproduce the transcription from [the JSON data](certificates/franel_positive_certificate.json), use Python 3.10 or later in a disposable copy of the project:

```sh
python scripts/generate_bulk.py certificates/franel_positive_certificate.json
python scripts/generate_low.py certificates/franel_positive_certificate.json Franel/LowCertificates.lean
lake build
lake env lean Franel/Audit.lean
```

The first command writes `Franel/Certificates.lean` relative to the generator's own location. The second writes the explicitly supplied output path. Both generators use only the Python standard library. Inspect the resulting diff; line endings may differ between Windows and Linux.

The low-degree JSON arrays are in descending order and have a denominator-clearing factor. They are not directly the factorial-scaled coefficient vectors from the paper. The Lean predicate `Franel.Low.Valid` checks the exact scaling identity, including the two trailing zero coefficients.

## 5. Supplementary exact-arithmetic checks (optional)

These programs reproduce the algebraic certificate and consistency checks. They are not needed for the Lean proof and are not trusted by it.

```sh
python scripts/franel_low_degree_independent.py
python scripts/franel_integer_sweep.py
```

Both commands use only Python's standard library. The first verifies the fourteen low-degree polynomial certificates using integer polynomial arithmetic. The second is a finite numerical consistency check.

The main symbolic verifier requires SymPy:

```sh
python -m pip install sympy
python scripts/franel_positive_certificate.py
```

It reconstructs the general-band polynomial identities and the low-degree identities exactly. Its `--json` option can export the computed certificate data to a chosen path.

## 6. Recorded outcomes

The repository includes [Windows records](verification/windows/) and [Linux reproduction records](verification/linux/). Both environments successfully built the complete theorem and reproduced the standard three-axiom dependency list. Both also accepted the export in the official Lean kernel.

The low-degree coefficient computations use `decide +kernel`. The general-band identities use exact ring normalization. The local resource limits in the certificate modules increase the time and recursion budgets; they do not change the mathematical statements or disable kernel checking.

For the meaning of the verification steps, see the [Lean 4.36 reference manual](https://lean-lang.org/doc/reference/4.36.0/ValidatingProofs/).
