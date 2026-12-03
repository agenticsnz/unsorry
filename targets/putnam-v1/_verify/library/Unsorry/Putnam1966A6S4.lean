import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-- A finite-column correction to the quadratic profile gives a lower bound. -/
theorem putnam_1966_a6_lower (a : ℕ → (ℕ → ℝ))
    (ha : ∀ n ≥ 1, a n n = n ∧ ∀ m ≥ 1, m < n → a n m = m * Real.sqrt (1 + a n (m + 1)))
    (n m : ℕ) (hn : 1 ≤ n) (hm : 1 ≤ m) (hmn : m ≤ n) :
    (m : ℝ) * (m + 2) - (m : ℝ) * (m + 1) * (m + 2) / (n + 2) ≤ a n m := by
  let r : ℝ := ((n : ℝ) + 2)⁻¹
  have hd : 0 < (n : ℝ) + 2 := by positivity
  have hr : 0 ≤ r := inv_nonneg.mpr hd.le
  have hunit : ((n : ℝ) + 2) * r = 1 := mul_inv_cancel₀ hd.ne'
  rw [div_eq_mul_inv]
  refine Nat.decreasingInduction' (P := fun k =>
    (k : ℝ) * (k + 2) - (k : ℝ) * (k + 1) * (k + 2) * r ≤ a n k) ?_ hmn ?_
  · intro k hkn hmk ih
    push_cast at ih
    have hk : (0 : ℝ) ≤ k := Nat.cast_nonneg k
    have hle : (k : ℝ) ≤ n := by exact_mod_cast hkn.le
    have hgap : 0 ≤ 1 - ((k : ℝ) + 2) * r := by
      apply sub_nonneg.mpr
      calc
        ((k : ℝ) + 2) * r ≤ ((n : ℝ) + 2) * r :=
          mul_le_mul_of_nonneg_right (by linarith) hr
        _ = 1 := hunit
    have hrem : 0 ≤ ((k : ℝ) + 1) ^ 2 * (k + 2) * r * (1 - (k + 2) * r) :=
      mul_nonneg (mul_nonneg (mul_nonneg (sq_nonneg _) (by linarith)) hr) hgap
    have hs : ((k : ℝ) + 2) * (1 - (k + 1) * r) ≤ Real.sqrt (1 + a n (k + 1)) :=
      Real.le_sqrt_of_sq_le (by nlinarith only [ih, hrem])
    rw [(ha n hn).2 k (hm.trans hmk) hkn]
    calc
      _ = (k : ℝ) * ((k + 2) * (1 - (k + 1) * r)) := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_left hs hk
  · change (n : ℝ) * (n + 2) - n * (n + 1) * (n + 2) * r ≤ a n n
    rw [(ha n hn).1]
    calc
      _ = (n : ℝ) * (n + 2) - n * (n + 1) * ((n + 2) * r) := by ring
      _ ≤ _ := by rw [hunit]; linarith
