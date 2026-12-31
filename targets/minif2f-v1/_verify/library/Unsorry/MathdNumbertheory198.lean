import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_198 : 5 ^ 2005 % 100 = 25 := by
  have h : ∀ n : ℕ, 5 ^ (n + 2) % 100 = 25 := by
    intro n
    induction n with
    | zero => norm_num
    | succ n ih =>
      rw [Nat.succ_add, pow_succ, Nat.mul_mod, ih]
  rw [show (2005 : ℕ) = 2003 + 2 by rfl, h]
