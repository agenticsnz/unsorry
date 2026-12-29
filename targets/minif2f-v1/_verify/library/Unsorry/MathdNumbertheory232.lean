import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_232 (x y z : ZMod 31) (h₀ : x = 3⁻¹) (h₁ : y = 5⁻¹)
  (h₂ : z = (x + y)⁻¹) : z = 29 := by
  rw [h₂, h₀, h₁, ZMod.inv_eq_of_mul_eq_one 31 3 21 (by decide),
    ZMod.inv_eq_of_mul_eq_one 31 5 25 (by decide)]
  exact ZMod.inv_eq_of_mul_eq_one 31 _ 29 (by decide)
