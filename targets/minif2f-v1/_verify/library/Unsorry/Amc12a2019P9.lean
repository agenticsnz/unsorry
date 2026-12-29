import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12a_2019_p9 (a : ℕ → ℚ) (h₀ : a 1 = 1) (h₁ : a 2 = 3 / 7)
  (h₂ : ∀ n, a (n + 2) = a n * a (n + 1) / (2 * a n - a (n + 1))) :
  ↑(a 2019).den + (a 2019).num = 8078 := by
  have pair (k : ℕ) : a (k + 1) = 3 / (4 * (k : ℚ) + 3) ∧
      a (k + 2) = 3 / (4 * (k : ℚ) + 7) := by
    induction k with
    | zero => norm_num [h₀, h₁]
    | succ k ih =>
      have hd : 2 * (3 / (4 * (k : ℚ) + 3)) - 3 / (4 * (k : ℚ) + 7) =
          3 * (4 * (k : ℚ) + 11) / ((4 * k + 3) * (4 * k + 7)) := by
        field_simp
        ring
      constructor
      · rw [ih.2]
        push_cast
        ring
      · rw [h₂ (k + 1), ih.1, ih.2, hd]
        push_cast
        field_simp
        ring
  rw [(pair 2018).1]
  norm_num
