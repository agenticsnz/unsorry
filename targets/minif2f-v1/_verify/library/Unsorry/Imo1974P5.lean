import Mathlib

open BigOperators Real Nat Topology Rat

theorem imo_1974_p5 (a b c d s : ℝ) (h₀ : 0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d)
  (h₁ : s = a / (a + b + d) + b / (a + b + c) + c / (b + c + d) + d / (a + c + d)) :
  1 < s ∧ s < 2 := by
  obtain ⟨ha, hb, hc, hd⟩ := h₀
  rw [h₁]
  constructor
  · let t := a + b + c + d
    have one : a / t + b / t + c / t + d / t = 1 := by
      rw [← add_div, ← add_div, ← add_div]
      exact div_self (by unfold t; positivity : t ≠ 0)
    rw [← one]
    refine add_lt_add (add_lt_add (add_lt_add ?_ ?_) ?_) ?_
    all_goals
      apply div_lt_div_of_pos_left (by positivity) (by positivity)
      unfold t
      linarith
  · have hab : a / (a + b + d) + b / (a + b + c) < 1 := by
      calc
        _ < a / (a + b) + b / (a + b) := by
          apply _root_.add_lt_add <;> apply div_lt_div_of_pos_left (by positivity) (by positivity) <;>
            linarith
        _ = 1 := by rw [← add_div, div_self (by positivity)]
    have hcd : c / (b + c + d) + d / (a + c + d) < 1 := by
      calc
        _ < c / (c + d) + d / (c + d) := by
          apply _root_.add_lt_add <;> apply div_lt_div_of_pos_left (by positivity) (by positivity) <;>
            linarith
        _ = 1 := by rw [← add_div, div_self (by positivity)]
    linarith only [hab, hcd]
