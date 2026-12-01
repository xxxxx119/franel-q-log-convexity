module

public import Mathlib.Algebra.Polynomial.Coeff
public import Mathlib.Algebra.Polynomial.Eval.Coeff
public import Mathlib.Algebra.BigOperators.NatAntidiagonal
public import Mathlib.Data.Nat.Choose.Basic
public import Mathlib.Data.Rat.Cast.Order

@[expose] public section

open scoped BigOperators
open Finset Polynomial

namespace Franel

noncomputable def F (n : ℕ) : Polynomial ℤ :=
  ∑ k ∈ range (n + 1), monomial k ((n.choose k : ℤ) ^ 3)

noncomputable def D (n : ℕ) : Polynomial ℤ :=
  F (n - 1) * F (n + 1) - F n ^ 2

noncomputable def c (n d : ℕ) : ℤ := (D n).coeff d

@[simp] theorem coeff_F (n k : ℕ) : (F n).coeff k = (n.choose k : ℤ) ^ 3 := by
  classical
  simp only [F, finsetSum_coeff, coeff_monomial, Finsupp.single_apply]
  by_cases hk : k ≤ n
  · simp [Finset.mem_range, Nat.lt_succ_of_le hk]
  · simp [Finset.mem_range, Nat.choose_eq_zero_of_lt (Nat.lt_of_not_ge hk)]

theorem c_convolution (n d : ℕ) : c n d = ∑ k ∈ range (d + 1),
    (((n - 1).choose k : ℤ) ^ 3 * ((n + 1).choose (d - k) : ℤ) ^ 3 -
     (n.choose k : ℤ) ^ 3 * (n.choose (d - k) : ℤ) ^ 3) := by
  simp only [c, D, pow_two, coeff_sub, coeff_mul, coeff_F,
    Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk, Finset.sum_sub_distrib]

/-- Rational coefficient calculations use the canonical map from the integer polynomial. -/
theorem coeff_map_D (n d : ℕ) :
    ((D n).map (Int.castRingHom ℚ)).coeff d = (c n d : ℚ) := by
  simp [c]

end Franel
