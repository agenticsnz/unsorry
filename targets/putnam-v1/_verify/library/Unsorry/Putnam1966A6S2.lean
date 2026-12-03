import Mathlib.Data.Real.Sqrt

/-- Each entry on or below the diagonal in the Putnam 1966 A6 recurrence is nonnegative. -/
theorem putnam_1966_a6_nonneg (a : ℕ → (ℕ → ℝ))
    (ha : ∀ n ≥ 1, a n n = n ∧ ∀ m ≥ 1, m < n → a n m = m * Real.sqrt (1 + a n (m + 1)))
    (n m : ℕ) (hn : 1 ≤ n) (hm : 1 ≤ m) (hmn : m ≤ n) : 0 ≤ a n m := by
  rcases lt_or_eq_of_le hmn with hlt | rfl
  · rw [(ha n hn).2 m hm hlt]
    exact mul_nonneg (Nat.cast_nonneg _) (Real.sqrt_nonneg _)
  · rw [(ha _ hn).1]
    exact Nat.cast_nonneg _
