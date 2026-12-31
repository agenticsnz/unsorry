import Mathlib

open BigOperators Real Nat Topology Rat

theorem imo_1964_p1_2 (n : ℕ) : ¬7 ∣ 2 ^ n + 1 := by
  intro hd
  have h := (ZMod.natCast_eq_zero_iff _ _).mpr hd
  push_cast at h
  have hn : (2 : ZMod 7) ^ n = -1 := eq_neg_of_add_eq_zero_left h
  have hc : ((2 : ZMod 7) ^ n) ^ 3 = 1 := by
    rw [← pow_mul, Nat.mul_comm, pow_mul, show (2 : ZMod 7) ^ 3 = 1 by decide, one_pow]
  rw [hn] at hc
  exact (by decide : (-1 : ZMod 7) ^ 3 ≠ 1) hc
