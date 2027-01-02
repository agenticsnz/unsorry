import Mathlib

open BigOperators Real Nat Topology Rat

theorem amc12a_2016_p3 (f : ℝ → ℝ → ℝ)
  (h₀ : ∀ x, ∀ (y) (_ : y ≠ 0), f x y = x - y * Int.floor (x / y)) :
  f (3 / 8) (-(2 / 5)) = -(1 / 40) := by
  have hf : Int.floor ((3 / 8 : ℝ) / (-(2 / 5))) = -1 := by
    rw [Int.floor_eq_iff]
    norm_num
  rw [h₀ (3 / 8) (-(2 / 5)) (by norm_num), hf]
  norm_num
