import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_480 (f : ℝ → ℝ) (h₀ : ∀ x < 0, f x = -x ^ 2 - 1)
  (h₁ : ∀ x, 0 ≤ x ∧ x < 4 → f x = 2) (h₂ : ∀ x ≥ 4, f x = Real.sqrt x) : f π = 2 := by
  have rule (x : ℝ) :
      f x = if x < 0 then -x ^ 2 - 1 else if x < 4 then 2 else Real.sqrt x := by
    split_ifs with hneg hlt
    · exact h₀ x hneg
    · exact h₁ x ⟨le_of_not_gt hneg, hlt⟩
    · exact h₂ x (le_of_not_gt hlt)
  rw [rule π, if_neg (not_lt.mpr Real.pi_nonneg), if_pos Real.pi_lt_four]
