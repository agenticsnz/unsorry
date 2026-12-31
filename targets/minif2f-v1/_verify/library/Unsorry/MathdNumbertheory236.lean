import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_236 : 1999 ^ 2000 % 5 = 1 := by
  have h (k : ℕ) : 1999 ^ (2 * k) % 5 = 1 := by
    rw [pow_mul, Nat.pow_mod, show (1999 : ℕ) ^ 2 % 5 = 1 by decide, one_pow]
    norm_num
  rw [show (2000 : ℕ) = 2 * 1000 by rfl, h]
