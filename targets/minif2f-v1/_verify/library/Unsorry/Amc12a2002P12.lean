import Mathlib

/-!
Goal `amc12a-2002-p12` (AMC 12A 2002, Problem 12):
If `x^2 - 63 * x + k = 0` has distinct prime roots `a, b : ℕ`, then `a + b = 63` (odd),
so one of `a, b` is the unique even prime `2` and the other is `61`, giving `k = 122`.
-/

theorem amc12a_2002_p12 (f : ℝ → ℝ) (k : ℝ) (a b : ℕ)
    (h₀ : ∀ x, f x = x ^ 2 - 63 * x + k)
    (h₁ : f a = 0 ∧ f b = 0) (h₂ : a ≠ b) (h₃ : Nat.Prime a ∧ Nat.Prime b) : k = 122 := by
  have ha : (a : ℝ) ^ 2 - 63 * (a : ℝ) + k = 0 := by rw [← h₀]; exact h₁.1
  have hb : (b : ℝ) ^ 2 - 63 * (b : ℝ) + k = 0 := by rw [← h₀]; exact h₁.2
  have hdiff : ((a : ℝ) - (b : ℝ)) * ((a : ℝ) + (b : ℝ) - 63) = 0 := by
    linear_combination ha - hb
  have hne : (a : ℝ) - (b : ℝ) ≠ 0 := by
    intro h
    exact h₂ (by exact_mod_cast sub_eq_zero.mp h)
  have hsum_r : (a : ℝ) + (b : ℝ) = 63 := by
    linarith [(mul_eq_zero.mp hdiff).resolve_left hne]
  have hsum : a + b = 63 := by exact_mod_cast hsum_r
  rcases h₃.1.eq_two_or_odd with rfl | ha_odd
  · norm_num at ha
    linarith
  · rcases h₃.2.eq_two_or_odd with rfl | hb_odd
    · norm_num at hb
      linarith
    · omega
