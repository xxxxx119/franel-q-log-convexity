# Prior-art check

**Last checked: 1 December 2026.**

## Exact scope

This project proves the **first assertion of Conjecture 1.1(i)** in Zhi-Wei
Sun's *A family of polynomials and related congruences and series*. For

\[
F_n(q)=\sum_{k=0}^{n}\binom{n}{k}^{3}q^k,
\]

the assertion is that every coefficient of
\(F_{n-1}(q)F_{n+1}(q)-F_n(q)^2\) is nonnegative for every integer
\(n\ge9\). This is precisely the statement that the sequence
\((F_n(q))_{n\ge8}\) is coefficientwise \(q\)-log-convex.

The project does not claim to resolve the other assertions grouped under
Conjecture 1.1.

## Primary sources for the conjecture

- [Sun, arXiv:2505.02767v4](https://arxiv.org/html/2505.02767v4),
  Conjecture 1.1(i), first assertion. Version 4 is dated 10 February 2026;
  the paper appeared in *Frontiers in Combinatorics and Number Theory* 2
  (2026), 1–22.
- [Sun's MathOverflow question and comments, question 479301](https://mathoverflow.net/questions/479301/on-the-polynomials-sum-k-0n-binomnkkm-qk).
  Sun stated the cubic Franel conjecture in a comment dated 21 September
  2024. The answer visible at the time of this check gives a counterexample
  for a different, rising-binomial family; it does not settle the Franel
  assertion.

## Nearby results that are different

- [QNcm7Qef8A/sun-double-binomial](https://github.com/QNcm7Qef8A/sun-double-binomial)
  addresses Conjecture 1.1(ii), involving
  \(\sum_{i,j}\binom ni^m\binom nj^m\binom{i+j}{i}q^{i+j}\).
  Its accompanying Franel argument concerns the scalar numbers
  \(\sum_k\binom nk^r\), for \(r=3,4\), rather than coefficientwise
  positivity of the polynomials studied here.
- [CoPEER's SunQLogConvex.lean](https://github.com/qqliu/CoPEER/blob/105523fdaf018b62eaf2883347724dfe79935611/mathematics/extensions/09_sun_qlogconvex/SunQLogConvex.lean)
  refutes the universal assertion about
  \(\sum_k\binom{n+k}{k}^{m}q^k\). Its scope statement explicitly excludes
  the cubic Franel assertion.
- [open-math-agents' proof associated with arXiv:2505.02767](https://github.com/lefttosolve2/open-math-agents/blob/6ced483a317bd1f65e519686ae9318569ff2d076/proofs/arxiv-2505.02767.lean)
  formalizes identities from **Theorem** 1.1 of the source paper, not
  **Conjecture** 1.1.
- [LuminaBench's Sun prime-three counterexample](https://github.com/LuminaBench/solved-conjectures/blob/67c273b85056f77609232f1ee5d73dfd6ab084b6/solves/sun-prime-three-counterexample/README.md)
  concerns Conjecture 4.6 of the same paper.
- [vclm808/lean-agent-proofs](https://github.com/vclm808/lean-agent-proofs)
  includes a Franel supercongruence announced in November 2026. Its theorem
  concerns a weighted sum modulo a prime square, not polynomial
  coefficient inequalities.

## Search scope and conclusion

The check included English and Chinese web searches, searches restricted to
recent results, the original arXiv paper and MathOverflow discussion,
direct GitHub repository/code/commit searches, public AI proof catalogs,
and web searches restricted to Zenodo. Search terms included combinations
of `Franel`, `q-log-convexity`, `coefficientwise`, `proof`, `Lean`, the exact
source identifier `2505.02767`, and `franel_q_log_convex`. Potential matches
were distinguished by their defining formulas and theorem statements.

**No earlier complete proof of the exact assertion was identified in this
search.** This is a dated search result, not a guarantee of priority or an
exhaustive bibliography. Search indexes may omit recent material, works
may use different terminology, and unpublished or private results are
outside the scope of this check.
