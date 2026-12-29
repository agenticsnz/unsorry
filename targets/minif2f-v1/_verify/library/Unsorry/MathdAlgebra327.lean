import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_327 (a : ℝ) (h₀ : 1 / 5 * abs (9 + 2 * a) < 1) : -7 < a ∧ a < -2 := by
  have h : |9 + 2 * a| < 5 := by linarith
  rw [abs_lt] at h
  constructor <;> linarith
