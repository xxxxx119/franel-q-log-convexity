module

public import Franel.Definitions
public import Mathlib.Algebra.Polynomial.Reverse

@[expose] public section

open Polynomial
namespace Franel

theorem natDegree_F_le (n : ℕ) : (F n).natDegree ≤ n := by
  apply natDegree_le_iff_coeff_eq_zero.mpr
  intro k hk
  simp [Nat.choose_eq_zero_of_lt hk]

theorem reflect_F (n : ℕ) : (F n).reflect n = F n := by
  ext k
  by_cases hk : k ≤ n
  · simp [revAt_le hk, Nat.choose_symm hk]
  · simp [revAt_eq_self_of_lt (Nat.lt_of_not_ge hk)]

private theorem product_symmetric (a b d : ℕ) (hd : d ≤ a + b) :
    (F a * F b).coeff d = (F a * F b).coeff (a + b - d) := by
  have h : (F a * F b).reflect (a + b) = F a * F b := by
    rw [reflect_mul _ _ (natDegree_F_le a) (natDegree_F_le b), reflect_F, reflect_F]
  simpa only [coeff_reflect, revAt_le hd] using
    (congrArg (fun p : Polynomial ℤ => p.coeff d) h).symm

theorem c_symmetric (n d : ℕ) (hn : 1 ≤ n) (hd : d ≤ 2 * n) :
    c n d = c n (2 * n - d) := by
  have ha : n - 1 + (n + 1) = 2 * n := by omega
  have hb : n + n = 2 * n := by omega
  have h₁ := product_symmetric (n-1) (n+1) d (by omega)
  have h₂ := product_symmetric n n d (by omega)
  rw [ha] at h₁
  rw [hb] at h₂
  simp only [c, D, pow_two, coeff_sub]
  rw [h₁, h₂]

theorem c_zero (n : ℕ) : c n 0 = 0 := by simp [c, D, pow_two]

theorem c_top (n : ℕ) (hn : 1 ≤ n) : c n (2 * n) = 0 := by
  simpa using (c_symmetric n (2*n) hn le_rfl).trans (by simpa using c_zero n)

theorem c_above (n d : ℕ) (hn : 1 ≤ n) (hd : 2 * n < d) : c n d = 0 := by
  apply coeff_eq_zero_of_natDegree_lt
  apply lt_of_le_of_lt _ hd
  unfold D
  apply (natDegree_sub_le _ _).trans
  apply max_le
  · apply (natDegree_mul_le).trans
    have h₁ := natDegree_F_le (n - 1)
    have h₂ := natDegree_F_le (n + 1)
    omega
  · rw [pow_two]
    exact natDegree_mul_le.trans (by have := natDegree_F_le n; omega)

theorem c_eight_two : c 8 2 = -84 := by
  rw [c_convolution]
  decide

end Franel
