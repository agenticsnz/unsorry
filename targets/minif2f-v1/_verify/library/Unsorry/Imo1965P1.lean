import Mathlib

open BigOperators Real Nat Topology Rat

theorem imo_1965_p1 (x : ℝ) (h₀ : 0 ≤ x) (h₁ : x ≤ 2 * π)
  (h₂ : 2 * Real.cos x ≤ abs (Real.sqrt (1 + Real.sin (2 * x)) - Real.sqrt (1 - Real.sin (2 * x))))
  (h₃ : abs (Real.sqrt (1 + Real.sin (2 * x)) - Real.sqrt (1 - Real.sin (2 * x))) ≤ Real.sqrt 2) :
  π / 4 ≤ x ∧ x ≤ 7 * π / 4 := by
  have hc : Real.cos x ≤ Real.cos (π / 4) := by
    rw [Real.cos_pi_div_four]
    linarith only [h₂.trans h₃]
  have lower (t : ℝ) (ht : 0 ≤ t) (h : Real.cos t ≤ Real.cos (π / 4)) : π / 4 ≤ t := by
    by_contra! hlt
    exact (Real.cos_lt_cos_of_nonneg_of_le_pi ht (by linarith [Real.pi_pos]) hlt).not_ge h
  refine ⟨lower x h₀ hc, ?_⟩
  have hr := lower (2 * π - x) (sub_nonneg.mpr h₁) (by rwa [Real.cos_two_pi_sub])
  linarith only [hr]
