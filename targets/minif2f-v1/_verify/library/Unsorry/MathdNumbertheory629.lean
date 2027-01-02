import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_numbertheory_629 : IsLeast { t : ℕ | 0 < t ∧ Nat.lcm 12 t ^ 3 = (12 * t) ^ 2 } 18 := by
  constructor
  · change 0 < 18 ∧ Nat.lcm 12 18 ^ 3 = (12 * 18) ^ 2
    decide +kernel
  · intro t ht
    change 0 < t ∧ Nat.lcm 12 t ^ 3 = (12 * t) ^ 2 at ht
    by_contra! hn
    have hl := ht.1
    interval_cases t <;> revert ht <;> decide +kernel
