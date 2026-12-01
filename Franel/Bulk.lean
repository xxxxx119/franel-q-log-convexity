module

public import Franel.Certificates
public import Franel.Kernel
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

public section

namespace Franel

/-- After summation the two fluxes vanish, leaving the three even powers. -/
theorem positive_kernel_sum (n d : ℕ) (hn : 1 ≤ n) (hdn : d ≤ n) (a b : ℚ)
    (ha : 15+a = (d : ℚ)) (hb : 15+a+b = (n : ℚ)) :
    C n * Ω n d * (c n d : ℚ) =
      ∑ k ∈ Finset.range (d+1), z n d k * (H4.eval a b * (x d k)^4
        + H6.eval a b * (x d k)^6 + H8.eval a b * (x d k)^8) := by
  calc
    _ = Ω n d * (∑ k ∈ Finset.range (d+1), z n d k * P n d (x d k))
        + Anum n d * (∑ k ∈ Finset.range (d+1), z n d k * T 1 n d (x d k))
        + Bnum n d * (∑ k ∈ Finset.range (d+1), z n d k * T 3 n d (x d k)) := by
          rw [← kernel_sum n d hn hdn, telescope_sum 1 n d hdn, telescope_sum 3 n d hdn]
          ring
    _ = ∑ k ∈ Finset.range (d+1), z n d k * (Ω n d * P n d (x d k)
        + Anum n d * T 1 n d (x d k) + Bnum n d * T 3 n d (x d k)) := by
          simp only [Finset.mul_sum, ← Finset.sum_add_distrib]
          apply Finset.sum_congr rfl
          intros
          ring
    _ = _ := by
          apply Finset.sum_congr rfl
          intro k _
          rw [← hb, ← ha, cleared_kernel]

theorem bulk_pos (n d : ℕ) (hd : 15 ≤ d) (hdn : d ≤ n) : 0 < c n d := by
  let a : ℚ := (d : ℚ)-15
  let b : ℚ := (n : ℚ)-d
  have had : 15+a = (d : ℚ) := by dsimp [a]; ring
  have hbn : 15+a+b = (n : ℚ) := by dsimp [a,b]; ring
  have ha : 0 ≤ a := sub_nonneg.mpr (by exact_mod_cast hd)
  have hb : 0 ≤ b := sub_nonneg.mpr (by exact_mod_cast hdn)
  have hΩ : 0 < Ω n d := by
    rw [← hbn, ← had, denominator_shift]
    exact H0.eval_pos H0_coefficients.1 a b ha hb
  have h4 := H4.eval_pos H4_coefficients.1 a b ha hb
  have h6 := H6.eval_pos H6_coefficients.1 a b ha hb
  have h8 := H8.eval_pos H8_coefficients.1 a b ha hb
  have hdq : (0 : ℚ) < d := by exact_mod_cast (show 0 < d by omega)
  have hnq : (0 : ℚ) < n := by exact_mod_cast (show 0 < n by omega)
  have hC : 0 < C n := by unfold C; positivity
  have hpos : 0 < C n * Ω n d * (c n d : ℚ) := by
    rw [positive_kernel_sum n d (by omega) hdn a b had hbn]
    apply Finset.sum_pos'
    · intro k _
      have hz : 0 ≤ z n d k := by unfold z; positivity
      positivity
    · refine ⟨0, Finset.mem_range.mpr (by omega), ?_⟩
      have hchoose : (0 : ℚ) < (n+1).choose d := by
        exact_mod_cast (Nat.choose_pos (show d ≤ n+1 by omega))
      have hz : 0 < z n d 0 := by
        simp only [z, Nat.choose_zero_right, Nat.sub_zero, Nat.cast_one, one_pow, one_mul]
        exact pow_pos hchoose _
      have hx : x d 0 ≠ 0 := by
        simp only [x, Nat.cast_zero, zero_sub]
        linarith
      have hX4 : 0 < (x d 0)^4 := by positivity
      positivity
  have hcoef := pos_of_mul_pos_right hpos (mul_pos hC hΩ).le
  exact_mod_cast hcoef

end Franel
