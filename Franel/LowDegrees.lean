module

public import Franel.LowBridge
public import Franel.LowCertificates

@[expose] public section

namespace Franel

/-- The JSON numerator equals its own denominator times the original coefficient. -/
theorem low_json_identity (d t : ℕ) (hd : 1 ≤ d) (h14 : d ≤ 14) :
    Low.value (t : ℤ) (Low.data d).coefficients =
      (Low.data d).denominator * c ((Low.data d).shift + t) d := by
  obtain ⟨heq, hshift, _, _, _⟩ := Low.valid_of_band d hd h14
  have hh : 1 ≤ (Low.data d).shift := by rw [hshift]; omega
  have he := congrArg (Low.value (t : ℤ)) heq
  rw [Low.value_scale, Low.value_scale, Low.value_padded, Low.value_K _ _ _ hh] at he
  have hfac : 0 < (d.factorial : ℤ)^3 := pow_pos (by exact_mod_cast Nat.factorial_pos d) _
  apply (mul_left_cancel₀ (ne_of_gt hfac))
  simpa only [Int.cast_id, mul_left_comm] using he.symm

theorem low_pos (n d : ℕ) (hn : 9 ≤ n) (hd : 1 ≤ d) (h14 : d ≤ 14)
    (hdn : d ≤ n) : 0 < c n d := by
  obtain ⟨_, hshift, hm, hc, hcoeff, _, _⟩ := Low.valid_of_band d hd h14
  let t := n - (Low.data d).shift
  have hnt : (Low.data d).shift + t = n := by dsimp [t]; rw [hshift]; omega
  simp only [List.all_eq_true, decide_eq_true_eq] at hcoeff
  have hpos := Low.value_pos t (Low.data d).coefficients hc
    (by intro a ha; exact (hcoeff a ha).le)
  rw [low_json_identity d t hd h14, hnt] at hpos
  exact pos_of_mul_pos_right hpos hm.le

end Franel
