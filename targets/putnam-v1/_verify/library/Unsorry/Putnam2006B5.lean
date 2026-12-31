import Mathlib

open Set
noncomputable abbrev putnam_2006_b5_solution : ℝ := 1 / 16

theorem putnam_2006_b5 (I J : (ℝ → ℝ) → ℝ)
  (hI : I = fun f ↦ ∫ x in (0)..1, x ^ 2 * (f x))
  (hJ : J = fun f ↦ ∫ x in (0)..1, x * (f x) ^ 2) :
  IsGreatest
    {y | ∃ f : ℝ → ℝ, ContinuousOn f (Icc 0 1) ∧ I f - J f = y}
    putnam_2006_b5_solution := by
  subst I J
  have bound : (∫ x : ℝ in (0)..1, x ^ 3 / 4) = putnam_2006_b5_solution := by
    rw [intervalIntegral.integral_div, integral_pow]
    norm_num [putnam_2006_b5_solution]
  have sub (f : ℝ → ℝ) (hf : ContinuousOn f (Icc 0 1)) :
      (∫ x in (0 : ℝ)..1, x ^ 2 * f x) - (∫ x in (0 : ℝ)..1, x * f x ^ 2) =
        ∫ x in (0 : ℝ)..1, x ^ 2 * f x - x * f x ^ 2 := by
    have h₁ := (continuousOn_id.pow 2).mul hf
    have h₂ := continuousOn_id.mul (hf.pow 2)
    exact (intervalIntegral.integral_sub
      (h₁.intervalIntegrable_of_Icc (by norm_num : (0 : ℝ) ≤ 1))
      (h₂.intervalIntegrable_of_Icc (by norm_num : (0 : ℝ) ≤ 1))).symm
  constructor
  · refine ⟨fun x => x / 2, by fun_prop, ?_⟩
    rw [sub _ (by fun_prop), ← bound]
    apply intervalIntegral.integral_congr
    intro x _
    ring
  · rintro y ⟨f, hf, rfl⟩
    rw [sub f hf, ← bound]
    refine intervalIntegral.integral_mono_on (by norm_num) ?_ ?_ ?_
    · apply ContinuousOn.intervalIntegrable_of_Icc (by norm_num)
      exact ((continuousOn_id.pow 2).mul hf).sub (continuousOn_id.mul (hf.pow 2))
    · exact Continuous.intervalIntegrable (by fun_prop) _ _
    · intro x hx
      nlinarith only [mul_nonneg hx.1 (sq_nonneg (f x - x / 2))]
