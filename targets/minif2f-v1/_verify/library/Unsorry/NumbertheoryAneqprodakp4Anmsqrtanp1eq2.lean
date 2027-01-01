import Mathlib

set_option maxHeartbeats 0
open BigOperators Real Nat Topology Rat

theorem numbertheory_aneqprodakp4_anmsqrtanp1eq2 (a : ℕ → ℝ) (h₀ : a 0 = 1)
  (h₁ : ∀ n, a (n + 1) = (∏ k ∈ Finset.range (n + 1), a k) + 4) :
  ∀ n ≥ 1, a n - Real.sqrt (a (n + 1)) = 2 := by
  have he (m : ℕ) : a (m + 2) = (a (m + 1) - 2) ^ 2 := by
    rw [h₁ (m+1), Finset.prod_range_succ, h₁ m]
    ring
  have hl (m : ℕ) : 4 ≤ a (m + 1) := by
    induction m with
    | zero =>
      rw [h₁]
      norm_num [h₀]
    | succ m ih =>
      rw [he m]
      nlinarith
  rintro (_|m) hn
  · omega
  change a (m+1) - Real.sqrt (a (m+2)) = 2
  rw [he, Real.sqrt_sq (by linarith [hl m])]
  ring
