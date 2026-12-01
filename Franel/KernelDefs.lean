module

public import Mathlib.Data.Nat.Choose.Basic
public import Mathlib.Data.Rat.Cast.Order

@[expose] public section

namespace Franel

def z (n d k : ℕ) : ℚ :=
  ((n+1).choose k : ℚ)^3 * ((n+1).choose (d-k) : ℚ)^3

def x (d k : ℕ) : ℚ := (k : ℚ) - (d : ℚ)/2

def C (n : ℚ) : ℚ := n^3 * (n+1)^6

def P (n d X : ℚ) : ℚ :=
  let v := n+1-d/2
  (n+1)^3/2 * ((v-X)^3 * (v-X-1)^3 + (v+X)^3 * (v+X-1)^3)
    - n^3 * (v^2-X^2)^3

def T (j : ℕ) (n d X : ℚ) : ℚ :=
  let r := d/2
  let v := n+1-r
  (v-X)^3 * (r-X)^3 * (X+1/2)^j - (r+X)^3 * (v+X)^3 * (X-1/2)^j

end Franel
