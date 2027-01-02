import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12a_2010_p10 (p q : ℝ) (a : ℕ → ℝ) (h₀ : ∀ n, a (n + 2) - a (n + 1) = a (n + 1) - a n)
  (h₁ : a 1 = p) (h₂ : a 2 = 9) (h₃ : a 3 = 3 * p - q) (h₄ : a 4 = 3 * p + q) : a 2010 = 8041 := by
  have d (n : ℕ) : a (n + 1) - a n = 4 := by
    induction n with
    | zero =>
      have e₀ := h₀ 0
      have e₁ := h₀ 1
      have e₂ := h₀ 2
      norm_num at e₀ e₁ e₂ ⊢
      linarith only [e₀, e₁, e₂, h₁, h₂, h₃, h₄]
    | succ n ih => exact (h₀ n).trans ih
  have formula (n : ℕ) : a n = 4 * (n : ℝ) + 1 := by
    induction n with
    | zero =>
      have e₀ := d 0
      have e₁ := d 1
      norm_num at e₀ e₁ ⊢
      linarith only [e₀, e₁, h₂]
    | succ n ih =>
      push_cast
      linarith only [d n, ih]
  rw [formula]
  norm_num
