import Mathlib

theorem dist_sq_eq_coord_sq (p q : EuclideanSpace ℝ (Fin 2)) : (dist p q) ^ 2 = (p 0 - q 0) ^ 2 + (p 1 - q 1) ^ 2 := by
  rw [dist_eq_norm, EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]
  simp [Real.norm_eq_abs, sq_abs]
