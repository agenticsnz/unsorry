import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem mathd_algebra_69 (rows seats : ℕ) (h₀ : rows * seats = 450)
  (h₁ : (rows + 5) * (seats - 3) = 450) : rows = 25 := by
  have hs : 3 ≤ seats := by
    by_contra! h
    rw [Nat.sub_eq_zero_of_le h.le, mul_zero] at h₁
    contradiction
  have he : (rows + 5) * seats = 450 + (rows + 5) * 3 := by
    rw [← h₁, ← mul_add, Nat.sub_add_cancel hs]
  have hr : 5 * seats = 3 * rows + 15 := by nlinarith
  have hc := congrArg (fun k : ℕ => rows * k) hr
  dsimp at hc
  nlinarith
