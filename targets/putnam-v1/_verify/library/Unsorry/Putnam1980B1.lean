import Mathlib

open Real
abbrev putnam_1980_b1_solution : Set ℝ := {c : ℝ | c ≥ 1 / 2}

theorem putnam_1980_b1 (c : ℝ)
: (∀ x : ℝ, (exp x + exp (-x)) / 2 ≤ exp (c * x ^ 2)) ↔ c ∈ putnam_1980_b1_solution := by
  simp only [← Real.cosh_eq]
  change _ ↔ 1 / 2 ≤ c
  constructor
  · intro h
    have lower (x : ℝ) (hx : 0 < x) : 1 + x ^ 2 / 2 ≤ Real.cosh x := by
      have hs : x / 2 ≤ Real.sinh (x / 2) := Real.self_le_sinh_iff.mpr (by positivity)
      have hd := Real.cosh_two_mul (x / 2)
      rw [show 2 * (x / 2) = x by ring] at hd
      nlinarith [Real.cosh_sq_sub_sinh_sq (x / 2),
        pow_le_pow_left₀ (by positivity) hs 2]
    -- Compare with the tangent inequality for exp at the negative exponent.
    have upper (u : ℝ) : Real.exp u ≤ 1 + u * Real.exp u := by
      have he := mul_le_mul_of_nonneg_right (Real.add_one_le_exp (-u)) (Real.exp_pos u).le
      rw [← Real.exp_add, neg_add_cancel, Real.exp_zero] at he
      linarith
    have bound (x : ℝ) (hx : 0 < x) : 1 / 2 ≤ c * Real.exp (c * x ^ 2) := by
      apply le_of_mul_le_mul_right _ (sq_pos_of_pos hx)
      linarith [lower x hx, h x, upper (c * x ^ 2)]
    have hc : Continuous (fun x : ℝ => c * Real.exp (c * x ^ 2)) := by fun_prop
    have ht : Filter.Tendsto (fun x : ℝ => c * Real.exp (c * x ^ 2))
        (nhdsWithin 0 (Set.Ioi 0)) (nhds c) := by
      simpa using (hc.continuousWithinAt (x := 0) (s := Set.Ioi 0)).tendsto
    exact ge_of_tendsto ht (Filter.eventually_of_mem self_mem_nhdsWithin bound)
  · intro hc x
    exact (Real.cosh_le_exp_half_sq x).trans
      (Real.exp_le_exp.mpr (by nlinarith [mul_le_mul_of_nonneg_right hc (sq_nonneg x)]))
