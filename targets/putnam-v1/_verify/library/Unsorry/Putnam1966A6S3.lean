import Unsorry.Putnam1966A6S1

/-- The quadratic bound propagates backwards from the diagonal of the recurrence. -/
theorem putnam_1966_a6_upper (a : ℕ → (ℕ → ℝ))
    (ha : ∀ n ≥ 1, a n n = n ∧ ∀ m ≥ 1, m < n → a n m = m * Real.sqrt (1 + a n (m + 1)))
    (n m : ℕ) (hn : 1 ≤ n) (hm : 1 ≤ m) (hmn : m ≤ n) : a n m ≤ (m : ℝ) * (m + 2) := by
  refine Nat.decreasingInduction' (P := fun k => a n k ≤ (k : ℝ) * (k + 2)) ?_ hmn ?_
  · intro k hkn hmk ih
    have hk : (0 : ℝ) ≤ k := Nat.cast_nonneg k
    have hnext : a n (k + 1) ≤ ((k : ℝ) + 1) * (k + 3) := by
      push_cast at ih
      linarith
    rw [(ha n hn).2 k (hm.trans hmk) hkn]
    apply mul_le_mul_of_nonneg_left _ hk
    calc
      Real.sqrt (1 + a n (k + 1)) ≤ Real.sqrt (1 + ((k : ℝ) + 1) * (k + 3)) :=
        Real.sqrt_le_sqrt (add_le_add_right hnext 1)
      _ = k + 2 := putnam_1966_a6_sqrt_identity k hk
  · change a n n ≤ (n : ℝ) * (n + 2)
    rw [(ha n hn).1]
    nlinarith [sq_nonneg (n : ℝ), Nat.cast_nonneg (α := ℝ) n]
