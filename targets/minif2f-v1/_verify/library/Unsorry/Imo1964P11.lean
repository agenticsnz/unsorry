import Mathlib

open BigOperators Real Nat Topology Rat

theorem imo_1964_p1_1 (n : ℕ) (h₀ : 7 ∣ 2 ^ n - 1) : 3 ∣ n := by
  have hp : (1 : ℕ) ≤ 2 ^ n := by
    exact Nat.one_le_iff_ne_zero.mpr (by positivity)
  have h := (ZMod.natCast_eq_zero_iff _ _).mpr h₀
  rw [Nat.cast_sub hp, sub_eq_zero] at h
  push_cast at h
  haveI : Fact (Nat.Prime 3) := ⟨by decide⟩
  have ho : orderOf (2 : ZMod 7) = 3 := orderOf_eq_prime (by decide) (by decide)
  rw [← ho]
  exact orderOf_dvd_of_pow_eq_one h
