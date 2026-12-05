import Mathlib

/-!
Goal `amc12a-2002-p1` (AMC 12A 2002, Problem 1):
Factoring `f x = (2 * x + 3) * (x - 4) + (2 * x + 3) * (x - 6) = 2 * (2 * x + 3) * (x - 5)`
shows `f ⁻¹' {0} = {-3 / 2, 5}`, whose sum is `7 / 2`.
-/

theorem amc12a_2002_p1 (f : ℂ → ℂ)
    (h₀ : ∀ x, f x = (2 * x + 3) * (x - 4) + (2 * x + 3) * (x - 6))
    (h₁ : Fintype (f ⁻¹' {0})) : (∑ y ∈ (f ⁻¹' {0}).toFinset, y) = 7 / 2 := by
  have hset : (f ⁻¹' {0}).toFinset = {-3 / 2, 5} := by
    ext y
    simp only [Set.mem_toFinset, Set.mem_preimage, Set.mem_singleton_iff,
      Finset.mem_insert, Finset.mem_singleton, h₀]
    constructor
    · intro h
      have hfac : (2 * y + 3) * (y - 5) = 0 := by linear_combination h / 2
      rcases mul_eq_zero.mp hfac with h1 | h2
      · left; linear_combination h1 / 2
      · right; linear_combination h2
    · rintro (rfl | rfl) <;> norm_num
  rw [hset, Finset.sum_pair (by norm_num : (-3 / 2 : ℂ) ≠ 5)]
  norm_num
