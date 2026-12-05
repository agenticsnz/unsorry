import Mathlib

/-!
Goal `amc12-2000-p15` (AMC 12 2000, Problem 15):
From `f (x / 3) = x^2 + x + 1`, we have `f y = 9 * y^2 + 3 * y + 1`, so
`f y = 7 ↔ (3 * y - 2) * (y + 1) = 0 ↔ y ∈ {2 / 3, -1}`,
whose scaled sum `∑ y, y / 3` is `2 / 9 + (-1 / 3) = -1 / 9`.
-/

theorem amc12_2000_p15 (f : ℂ → ℂ) (h₀ : ∀ x, f (x / 3) = x ^ 2 + x + 1)
    (h₁ : Fintype (f ⁻¹' {7})) : (∑ y ∈ (f ⁻¹' {7}).toFinset, y / 3) = -1 / 9 := by
  have hset : (f ⁻¹' {7}).toFinset = {2 / 3, -1} := by
    ext y
    simp only [Set.mem_toFinset, Set.mem_preimage, Set.mem_singleton_iff,
      Finset.mem_insert, Finset.mem_singleton]
    have hfy : f y = (3 * y) ^ 2 + (3 * y) + 1 := by
      simpa [mul_div_cancel_left₀ y (by norm_num : (3 : ℂ) ≠ 0)] using h₀ (3 * y)
    rw [hfy]
    constructor
    · intro h
      have hfac : (3 * y - 2) * (y + 1) = 0 := by linear_combination h / 3
      rcases mul_eq_zero.mp hfac with h1 | h2
      · left; linear_combination h1 / 3
      · right; linear_combination h2
    · rintro (rfl | rfl) <;> norm_num
  rw [hset, Finset.sum_pair (by norm_num : (2 / 3 : ℂ) ≠ -1)]
  norm_num
