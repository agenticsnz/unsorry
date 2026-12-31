import Mathlib

open Set Function Metric
abbrev putnam_1998_b1_solution : ℝ := 6

theorem putnam_1998_b1 : sInf {((x + 1/x)^6 - (x^6 + 1/x^6) - 2)/((x + 1/x)^3 + (x^3 + 1/x^3)) | x > (0 : ℝ)} = putnam_1998_b1_solution := by
  unfold putnam_1998_b1_solution
  apply IsLeast.csInf_eq
  constructor
  · refine ⟨1, by norm_num, ?_⟩
    norm_num
  · rintro _ ⟨x, hx, rfl⟩
    have he : ((x + 1/x)^6 - (x^6 + 1/x^6) - 2) /
        ((x + 1/x)^3 + (x^3 + 1/x^3)) = 3 * (x + 1/x) := by
      apply (div_eq_iff (by positivity)).2
      field_simp
      ring
    rw [he]
    field_simp
    nlinarith [sq_nonneg (x - 1)]
