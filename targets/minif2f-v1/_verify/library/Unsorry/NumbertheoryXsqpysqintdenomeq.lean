import Mathlib

open BigOperators Real Nat Topology Rat

theorem numbertheory_xsqpysqintdenomeq (x y : ℚ) (h₀ : (x ^ 2 + y ^ 2).den = 1) : x.den = y.den := by
  have h := Rat.intCast_sub_den (x ^ 2 + y ^ 2).num (y ^ 2)
  rw [Rat.coe_int_num_of_den_eq_one h₀, add_sub_cancel_right, Rat.den_pow, Rat.den_pow] at h
  simpa only [Nat.sqrt_eq'] using congrArg Nat.sqrt h
