module

public import Franel.Main

open Franel

#check Franel.franel_q_log_convex
#check Franel.franel_coeff_pos
#check Franel.c_symmetric
#check Franel.c_zero
#check Franel.c_top
#check Franel.c_above
#check Franel.c_eight_two
#check Franel.Low.value_K
#check Franel.low_json_identity
#check Franel.kernel_sum
#check Franel.telescope_sum
#check Franel.denominator_shift
#check Franel.cleared_kernel
#check Franel.positive_kernel_sum

-- Restate the conclusions independently of the abbreviation for coefficients.
example (n : ℕ) (hn : 9 ≤ n) (d : ℕ) :
    0 ≤ (F (n - 1) * F (n + 1) - F n ^ 2).coeff d :=
  franel_q_log_convex n hn d

example (n : ℕ) (hn : 9 ≤ n) (d : ℕ) (hd : 1 ≤ d) (h₂ : d < 2 * n) :
    0 < (D n).coeff d := franel_coeff_pos n hn d hd h₂

example : (D 8).coeff 2 = -84 := c_eight_two

#print axioms Franel.franel_q_log_convex
#print axioms Franel.franel_coeff_pos
#print axioms Franel.c_symmetric
#print axioms Franel.c_zero
#print axioms Franel.c_top
#print axioms Franel.c_above
#print axioms Franel.c_eight_two
#print axioms Franel.low_json_identity
#print axioms Franel.positive_kernel_sum
