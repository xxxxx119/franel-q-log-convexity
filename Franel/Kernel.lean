module

public import Franel.Definitions
public import Franel.KernelDefs
public import Mathlib.Algebra.BigOperators.Intervals
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.NormNum

@[expose] public section

open scoped BigOperators

namespace Franel

abbrev ch (n k : ℕ) : ℚ := (n.choose k : ℚ)

/-- Cleared adjacent-row relation, including the first zero entry. -/
theorem row_step (m k : ℕ) (hk : k ≤ m+1) :
    ((m : ℚ)+1)*ch m k = ((m : ℚ)+1-k)*ch (m+1) k := by
  have h : ch m k * ((m+1 : ℕ) : ℚ) =
      ch (m+1) k * ((m+1-k : ℕ) : ℚ) := by
    exact_mod_cast Nat.choose_mul_succ_eq m k
  rw [Nat.cast_sub hk] at h
  push_cast at h
  linarith only [h]

theorem row_two (n k : ℕ) (hn : 1 ≤ n) (hk : k ≤ n) :
    ((n : ℚ)*((n : ℚ)+1))*ch (n-1) k =
      (((n : ℚ)+1-k)*((n : ℚ)-k))*ch (n+1) k := by
  have h := row_step (n-1) k (by omega)
  rw [show n-1+1 = n by omega, Nat.cast_sub hn] at h
  push_cast at h
  have h' : (n : ℚ)*ch (n-1) k = ((n : ℚ)-k)*ch n k := by linarith only [h]
  calc
    _ = ((n : ℚ)+1)*((n : ℚ)*ch (n-1) k) := by ring
    _ = ((n : ℚ)-k)*(((n : ℚ)+1)*ch n k) := by rw [h']; ring
    _ = _ := by rw [row_step n k (by omega)]; ring

private def unsym (n i j : ℚ) : ℚ :=
  (n+1)^3 * (n+1-i)^3 * (n-i)^3 - n^3 * ((n+1-i)*(n+1-j))^3

private theorem scaled_term (n i j : ℕ) (hn : 1 ≤ n) (hi : i ≤ n) (hj : j ≤ n) :
    C n * (ch (n-1) i ^3 * ch (n+1) j ^3 - ch n i ^3 * ch n j ^3) =
    (ch (n+1) i ^3 * ch (n+1) j ^3) * unsym n i j := by
  calc
    _ = (((n : ℚ)+1)*(((n : ℚ)*((n : ℚ)+1))*ch (n-1) i)*ch (n+1) j)^3 -
        ((n : ℚ)*(((n : ℚ)+1)*ch n i)*(((n : ℚ)+1)*ch n j))^3 := by
          unfold C
          ring
    _ = _ := by
      rw [row_two n i hn hi, row_step n i (by omega), row_step n j (by omega)]
      unfold unsym
      ring

private theorem P_avg (n d k : ℚ) :
    P n d (k-d/2) = (unsym n k (d-k) + unsym n (d-k) k)/2 := by
  unfold P unsym
  dsimp only
  rw [show n+1-d/2-(k-d/2) = n+1-k by ring,
      show n+1-d/2+(k-d/2) = n+1-(d-k) by ring,
      show (n+1-d/2)^2-(k-d/2)^2 = (n+1-k)*(n+1-(d-k)) by ring,
      show n+1-k-1 = n-k by ring, show n+1-(d-k)-1 = n-(d-k) by ring]
  ring

/-- The convolution is symmetrized by reflecting the full interval 0,...,d. -/
theorem kernel_sum (n d : ℕ) (hn : 1 ≤ n) (hdn : d ≤ n) :
    C n * (c n d : ℚ) =
      ∑ k ∈ Finset.range (d+1), z n d k * P n d (x d k) := by
  let raw (k : ℕ) := z n d k * unsym n k (d-k : ℕ)
  have hconv : C n * (c n d : ℚ) = ∑ k ∈ Finset.range (d+1), raw k := by
    rw [c_convolution]
    push_cast
    rw [Finset.mul_sum]
    apply Finset.sum_congr rfl
    intro k hk
    have hk' := Finset.mem_range.mp hk
    exact scaled_term n k (d-k) hn (by omega) (by omega)
  have href : (∑ k ∈ Finset.range (d+1), raw (d-k)) =
      ∑ k ∈ Finset.range (d+1), raw k := by
    simpa using Finset.sum_range_reflect raw (d+1)
  rw [hconv]
  calc
    _ = ∑ k ∈ Finset.range (d+1), (raw k + raw (d-k))/2 := by
      simp only [div_eq_mul_inv]
      rw [← Finset.sum_mul, Finset.sum_add_distrib, href]
      ring
    _ = _ := by
      apply Finset.sum_congr rfl
      intro k hk
      have hkd : k ≤ d := by have := Finset.mem_range.mp hk; omega
      have hkk : d-(d-k) = k := by omega
      have hsym : z n d (d-k) = z n d k := by simp only [z, hkk]; ring
      dsimp only [raw, x]
      rw [hkk, hsym, Nat.cast_sub hkd, P_avg]
      ring

private theorem col_step (m k : ℕ) (hk : k ≤ m) :
    ch m k * ((m : ℚ)-k) = ch m (k+1) * ((k : ℚ)+1) := by
  have h : ch m k * ((m-k : ℕ) : ℚ) = ch m (k+1) * ((k+1 : ℕ) : ℚ) := by
    exact_mod_cast (Nat.choose_succ_right_eq m k).symm
  simpa [Nat.cast_sub hk] using h

def leftFlux (n d k : ℕ) : ℚ :=
  (((n : ℚ)+1)-k)^3 * ((d : ℚ)-k)^3

def rightFlux (n d k : ℕ) : ℚ :=
  (k : ℚ)^3 * ((n : ℚ)+1-d+k)^3

theorem kernel_balance (n d k : ℕ) (hdn : d ≤ n) (hk : k < d) :
    z n d k * leftFlux n d k = z n d (k+1) * rightFlux n d (k+1) := by
  have h₁ := col_step (n+1) k (by omega)
  have h₂ := col_step (n+1) (d-(k+1)) (by omega)
  rw [show d-(k+1)+1 = d-k by omega] at h₂
  push_cast [Nat.cast_sub (show k+1 ≤ d by omega)] at h₁ h₂
  have h₃ : ch (n+1) (d-k) * ((d : ℚ)-k) =
      ch (n+1) (d-(k+1)) * ((n : ℚ)+1-d+(k+1)) := by linarith only [h₂]
  unfold z leftFlux rightFlux
  push_cast
  change _ = (ch (n+1) (k+1))^3 * (ch (n+1) (d-(k+1)))^3 *
      (((k : ℚ)+1)^3 * ((n : ℚ)+1-d+(k+1))^3)
  calc
    _ = ((ch (n+1) k * ((n : ℚ)+1-k)) *
         (ch (n+1) (d-k) * ((d : ℚ)-k)))^3 := by ring
    _ = _ := by rw [h₁, h₃]; ring

/-- Balance and the two vanishing endpoint fluxes work for every power j. -/
theorem telescope_sum (j n d : ℕ) (hdn : d ≤ n) :
    ∑ k ∈ Finset.range (d+1), z n d k * T j n d (x d k) = 0 := by
  let L (k : ℕ) := (z n d k * leftFlux n d k) * (x d k + 1/2)^j
  let R (k : ℕ) := (z n d k * rightFlux n d k) * (x d k - 1/2)^j
  have hl : L d = 0 := by simp [L, leftFlux]
  have hr : R 0 = 0 := by simp [R, rightFlux]
  have hshift (k : ℕ) (hk : k < d) : L k = R (k+1) := by
    dsimp only [L, R]
    rw [kernel_balance n d k hdn hk]
    have hx : x d k + 1/2 = x d (k+1) - 1/2 := by unfold x; push_cast; ring
    rw [hx]
  have hs : (∑ k ∈ Finset.range d, L k) = ∑ k ∈ Finset.range d, R (k+1) :=
    Finset.sum_congr rfl (fun k hk => hshift k (Finset.mem_range.mp hk))
  calc
    _ = ∑ k ∈ Finset.range (d+1), (L k - R k) := by
      apply Finset.sum_congr rfl
      intro k _
      dsimp only [T, L, R, x, leftFlux, rightFlux]
      rw [show (n : ℚ)+1-d/2-(k-d/2) = n+1-k by ring,
          show (d : ℚ)/2-(k-d/2) = d-k by ring,
          show (d : ℚ)/2+(k-d/2) = k by ring,
          show (n : ℚ)+1-d/2+(k-d/2) = n+1-d+k by ring]
      ring
    _ = 0 := by
      rw [Finset.sum_sub_distrib, Finset.sum_range_succ L d, Finset.sum_range_succ' R d,
        hl, hr, hs]
      ring

end Franel
