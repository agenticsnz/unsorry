import Mathlib

open Topology Filter Nat
abbrev putnam_1984_b2_solution : ℝ := 8

theorem putnam_1984_b2 (f : ℝ → ℝ → ℝ)
    (hf : ∀ u v : ℝ, f u v = (u - v) ^ 2 + (Real.sqrt (2 - u ^ 2) - 9 / v) ^ 2) :
    IsLeast {y | ∃ᵉ (u : Set.Ioo 0 √2) (v > 0), f u v = y} putnam_1984_b2_solution := by
  change IsLeast _ (8 : ℝ)
  constructor
  · have hu : 1 < Real.sqrt 2 := Real.lt_sqrt_of_sq_lt (by norm_num)
    refine ⟨⟨1, zero_lt_one, hu⟩, 3, by norm_num, ?_⟩
    rw [hf]
    change ((1 : ℝ) - 3) ^ 2 + (Real.sqrt (2 - (1 : ℝ) ^ 2) - 9 / 3) ^ 2 = 8
    norm_num
  · rintro y ⟨u, v, hv, rfl⟩
    rw [hf]
    have hu : (u : ℝ) ^ 2 ≤ 2 := by
      have ht := u.property.2
      have hp := u.property.1
      nlinarith [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    have hs := Real.sq_sqrt (sub_nonneg.mpr hu)
    have hp : 9 / v * v = (9 : ℝ) := div_mul_cancel₀ 9 hv.ne'
    nlinarith only [hs, hp, sq_nonneg (v - 9 / v), sq_nonneg (v - 3 * (u : ℝ)),
      sq_nonneg (9 / v - 3 * Real.sqrt (2 - (u : ℝ) ^ 2))]
