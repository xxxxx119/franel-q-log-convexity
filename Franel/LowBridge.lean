module

public import Franel.Definitions
public import Franel.LowArithmetic
import Mathlib.Tactic.Ring

@[expose] public section

namespace Franel.Low

theorem value_K (h d t : ℕ) (hh : 1 ≤ h) :
    value (t : ℤ) (K h d) = (d.factorial : ℤ)^3 * c (h+t) d := by
  rw [K, value_sumTo, c_convolution, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro k hk
  have hkd : k ≤ d := by simpa using hk
  have hfac : (d.choose k : ℤ) * (k.factorial : ℤ) * ((d-k).factorial : ℤ) =
      (d.factorial : ℤ) := by exact_mod_cast Nat.choose_mul_factorial_mul_factorial hkd
  have hm : h-1+t = h+t-1 := by omega
  have hp : h+1+t = h+t+1 := by omega
  simp only [term, value_scale, value_plus, value_cube, value_times, falling_value,
    hm, hp, Nat.descFactorial_eq_factorial_mul_choose, Nat.cast_mul, Int.cast_id]
  rw [← hfac]
  ring

end Franel.Low
