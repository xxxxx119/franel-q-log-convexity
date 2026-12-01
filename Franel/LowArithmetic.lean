module

public import Mathlib.Data.Nat.Choose.Basic
public import Mathlib.Algebra.Polynomial.Eval.Defs
public import Mathlib.Algebra.Order.Ring.Int
import Mathlib.Tactic.Ring

@[expose] public section

namespace Franel.Low

/-- Dense integer coefficients, starting with the constant term. -/
abbrev Coeffs := List ℤ

def value {R : Type*} [CommRing R] (x : R) : Coeffs → R
  | [] => 0
  | a :: p => (a : R) + x * value x p

def plus : Coeffs → Coeffs → Coeffs
  | [], q => q
  | a :: p, [] => a :: p
  | a :: p, b :: q => (a+b) :: plus p q

def scale (s : ℤ) (p : Coeffs) : Coeffs := p.map (s * ·)

def times : Coeffs → Coeffs → Coeffs
  | [], _ => []
  | a :: p, q => plus (scale a q) (0 :: times p q)

def cube (p : Coeffs) := times p (times p p)

theorem value_plus {R : Type*} [CommRing R] (x : R) (p q : Coeffs) :
    value x (plus p q) = value x p + value x q := by
  induction p generalizing q with
  | nil => simp [plus, value]
  | cons a p ih =>
    cases q with
    | nil => simp [plus, value]
    | cons b q => simp [plus, value, ih]; ring

theorem value_scale {R : Type*} [CommRing R] (x : R) (s : ℤ) (p : Coeffs) :
    value x (scale s p) = (s : R) * value x p := by
  induction p with
  | nil => simp [scale, value]
  | cons a p ih =>
    change (↑(s*a) : R) + x * value x (scale s p) = _
    rw [ih, Int.cast_mul, value]; ring

theorem value_times {R : Type*} [CommRing R] (x : R) (p q : Coeffs) :
    value x (times p q) = value x p * value x q := by
  induction p with
  | nil => simp [times, value]
  | cons a p ih => simp [times, value_plus, value_scale, value, ih]; ring

theorem value_cube {R : Type*} [CommRing R] (x : R) (p : Coeffs) :
    value x (cube p) = value x p ^ 3 := by
  simp only [cube, value_times]; ring

/-- At X the same evaluator gives a usual integer polynomial. -/
theorem eval_value_X (x : ℤ) (p : Coeffs) :
    (value (Polynomial.X : Polynomial ℤ) p).eval x = value x p := by
  induction p with
  | nil => simp [value]
  | cons a p ih => simp [value, ih, Polynomial.eval_add, Polynomial.eval_mul]

def falling (b : ℤ) : ℕ → Coeffs
  | 0 => [1]
  | k+1 => times [b - k, 1] (falling b k)

theorem falling_value (b t k : ℕ) :
    value (t : ℤ) (falling b k) = ((b+t).descFactorial k : ℤ) := by
  induction k with
  | zero => simp [falling, value]
  | succ k ih =>
    rw [falling, value_times, ih, Nat.descFactorial_succ, Nat.cast_mul]
    by_cases h : k ≤ b+t
    · rw [Nat.cast_sub h, Nat.cast_add]
      simp only [value, Int.cast_id, mul_zero, add_zero, mul_one]
      ring
    · rw [Nat.descFactorial_eq_zero_iff_lt.mpr (by omega : b+t < k)]
      simp

def sumTo (p : ℕ → Coeffs) : ℕ → Coeffs
  | 0 => []
  | k+1 => plus (sumTo p k) (p k)

theorem value_sumTo (t : ℤ) (p : ℕ → Coeffs) (l : ℕ) :
    value t (sumTo p l) = ∑ k ∈ Finset.range l, value t (p k) := by
  induction l with
  | zero => simp [sumTo, value]
  | succ k ih => rw [sumTo, value_plus, ih, Finset.sum_range_succ]

def term (h d k : ℕ) : Coeffs :=
  let U := times (falling (↑(h-1) : ℤ) k) (falling (↑(h+1) : ℤ) (d-k))
  let V := times (falling (h : ℤ) k) (falling (h : ℤ) (d-k))
  scale ((d.choose k : ℤ)^3) (plus (cube U) (scale (-1) (cube V)))

def K (h d : ℕ) : Coeffs := sumTo (term h d) (d+1)

theorem value_padded (t : ℤ) (p : Coeffs) :
    value t (p ++ [0,0]) = value t p := by
  induction p with
  | nil => simp [value]
  | cons _ p ih => simp [value, ih]

theorem value_nonneg (t : ℕ) (p : Coeffs) (hp : ∀ a ∈ p, 0 ≤ a) :
    0 ≤ value (t : ℤ) p := by
  induction p with
  | nil => simp [value]
  | cons a p ih =>
    exact add_nonneg (hp a (by simp))
      (mul_nonneg (Int.natCast_nonneg _) (ih (by intro b hb; exact hp b (by simp [hb]))))

theorem value_pos (t : ℕ) (p : Coeffs) (hc : 0 < p.headD 0)
    (hp : ∀ a ∈ p, 0 ≤ a) : 0 < value (t : ℤ) p := by
  cases p with
  | nil => simp at hc
  | cons a p =>
    exact add_pos_of_pos_of_nonneg hc
      (mul_nonneg (Int.natCast_nonneg _) (value_nonneg t p (by
        intro b hb; exact hp b (by simp [hb]))))

end Franel.Low
