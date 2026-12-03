import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.Linarith

open scoped RealInnerProductSpace

/-- Independent chord directions allow both perpendicular-bisector equations to be prescribed. -/
theorem exists_equidistant_point_of_directions_linearIndependent
    (A B C D : EuclideanSpace ℝ (Fin 2)) (h : LinearIndependent ℝ ![B - A, D - C]) :
    ∃ O : EuclideanSpace ℝ (Fin 2), dist O A = dist O B ∧ dist O C = dist O D := by
  let E := EuclideanSpace ℝ (Fin 2)
  let b := basisOfLinearIndependentOfCardEqFinrank h (by simp)
  let values : Fin 2 → ℝ := ![(‖B‖ ^ 2 - ‖A‖ ^ 2) / 2, (‖D‖ ^ 2 - ‖C‖ ^ 2) / 2]
  let φ : E →L[ℝ] ℝ := LinearMap.toContinuousLinearMap (b.constr ℝ values)
  let O := (InnerProductSpace.toDual ℝ E).symm φ
  have hinner (i : Fin 2) : ⟪O, b i⟫ = values i := by
    rw [show ⟪O, b i⟫ = φ (b i) from InnerProductSpace.toDual_symm_apply]
    exact b.constr_basis ℝ values i
  have equidistant (P Q : E) (hpq : ⟪O, Q - P⟫ = (‖Q‖ ^ 2 - ‖P‖ ^ 2) / 2) :
      dist O P = dist O Q := by
    apply (sq_eq_sq₀ dist_nonneg dist_nonneg).mp
    rw [dist_eq_norm, dist_eq_norm, norm_sub_sq_real, norm_sub_sq_real]
    rw [inner_sub_right] at hpq
    linarith
  exact ⟨O, equidistant A B (by simpa [b, values] using hinner 0),
    equidistant C D (by simpa [b, values] using hinner 1)⟩
