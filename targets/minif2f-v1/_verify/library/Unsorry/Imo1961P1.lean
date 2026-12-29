import Mathlib

open BigOperators Real Nat Topology Rat

theorem imo_1961_p1 (x y z a b : ℝ) (h₀ : 0 < x ∧ 0 < y ∧ 0 < z) (h₁ : x ≠ y) (h₂ : y ≠ z)
  (h₃ : z ≠ x) (h₄ : x + y + z = a) (h₅ : x ^ 2 + y ^ 2 + z ^ 2 = b ^ 2) (h₆ : x * y = z ^ 2) :
  0 < a ∧ b ^ 2 < a ^ 2 ∧ a ^ 2 < 3 * b ^ 2 := by
  obtain ⟨hx, hy, hz⟩ := h₀
  subst a
  have hs : 0 < x + y + z := by positivity
  refine ⟨hs, ?_, ?_⟩
  · linarith only [h₅, h₆, mul_pos hz hs]
  · linarith only [h₅, sq_pos_of_ne_zero (sub_ne_zero.mpr h₁),
      sq_pos_of_ne_zero (sub_ne_zero.mpr h₂), sq_pos_of_ne_zero (sub_ne_zero.mpr h₃)]
