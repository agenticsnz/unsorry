import Mathlib

open Set Filter Topology
abbrev putnam_1988_b2_solution : Prop := True

theorem putnam_1988_b2 : (∀ x y : ℝ, (y ≥ 0 ∧ y * (y + 1) ≤ (x + 1) ^ 2) → (y * (y - 1) ≤ x ^ 2)) ↔ putnam_1988_b2_solution := by
  refine ⟨fun _ => trivial, ?_⟩
  rintro _ x y ⟨hy,h⟩
  by_cases hsmall : y ≤ 1
  · exact le_trans (mul_nonpos_of_nonneg_of_nonpos hy (sub_nonpos.mpr hsmall)) (sq_nonneg _)
  by_cases hlarge : 2*x + 1 ≤ 2*y
  · linarith
  have hp : 0 ≤ (x - y + 1/2) * (x + y - 1/2) :=
    mul_nonneg (by linarith) (by linarith)
  nlinarith
