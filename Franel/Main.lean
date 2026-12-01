module

public import Franel.LowDegrees
public import Franel.Bulk
public import Franel.Symmetry

@[expose] public section

namespace Franel

private theorem lower_half_pos (n d : ℕ) (hn : 9 ≤ n) (hd : 1 ≤ d) (hdn : d ≤ n) :
    0 < c n d := by
  by_cases h : d ≤ 14
  · exact low_pos n d hn hd h hdn
  · exact bulk_pos n d (by omega) hdn

theorem franel_coeff_pos (n : ℕ) (hn : 9 ≤ n) (d : ℕ)
    (hd : 1 ≤ d) (h₂ : d < 2 * n) : 0 < c n d := by
  by_cases h : d ≤ n
  · exact lower_half_pos n d hn hd h
  · rw [c_symmetric n d (by omega) (by omega)]
    exact lower_half_pos n (2 * n - d) hn (by omega) (by omega)

theorem franel_q_log_convex (n : ℕ) (hn : 9 ≤ n) (d : ℕ) : 0 ≤ c n d := by
  by_cases hz : d = 0
  · simp [hz, c_zero]
  by_cases ht : d = 2 * n
  · rw [ht, c_top n (by omega)]
  by_cases h : 2 * n < d
  · rw [c_above n d (by omega) h]
  · exact (franel_coeff_pos n hn d (by omega) (by omega)).le

end Franel
