import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Int.Interval

/-- The final three indices contribute the stated terms and every other term is nonnegative. -/
theorem putnam_1962_b5_sum_ge_top_three (n : ℤ) (hn : n ≥ 3) :
    (1 : ℝ) + ((n - 1 : ℝ) / n) ^ (n : ℝ) + ((n - 2 : ℝ) / n) ^ (n : ℝ) ≤
      ∑ i ∈ Finset.Icc 1 n, ((i : ℝ) / n) ^ (n : ℝ) := by
  let f (i : ℤ) : ℝ := ((i : ℝ) / n) ^ (n : ℝ)
  have hn' : (0 : ℝ) < n := by exact_mod_cast (show (0 : ℤ) < n by omega)
  have hsub : ({n, n - 1, n - 2} : Finset ℤ) ⊆ Finset.Icc 1 n := by
    intro i hi
    simp only [Finset.mem_insert, Finset.mem_singleton] at hi
    exact Finset.mem_Icc.mpr (by omega)
  have hsum := Finset.sum_le_sum_of_subset_of_nonneg (f := f) hsub (by
    intro i hi _
    have hi' : (0 : ℤ) ≤ i := (by omega : (0 : ℤ) ≤ 1).trans (Finset.mem_Icc.mp hi).1
    exact Real.rpow_nonneg (div_nonneg (by exact_mod_cast hi') hn'.le) _)
  have h₁ : n ≠ n - 1 := by omega
  have h₂ : n ≠ n - 2 := by omega
  have h₃ : n - 1 ≠ n - 2 := by omega
  simpa [f, h₁, h₂, h₃, hn'.ne', add_assoc] using hsum
