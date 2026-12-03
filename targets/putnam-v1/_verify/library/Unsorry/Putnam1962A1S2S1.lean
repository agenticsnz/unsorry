import Mathlib.Data.Real.Basic
import Mathlib.LinearAlgebra.AffineSpace.FiniteDimensional

/-- Three noncollinear points cannot all lie on the line spanned by the first two. -/
theorem noncollinear_not_mem_line (d e x : ℝ × ℝ)
    (h : ¬ Collinear ℝ ({d, e, x} : Set (ℝ × ℝ))) :
    x ∉ affineSpan ℝ ({d, e} : Set (ℝ × ℝ)) := by
  intro hx
  apply h
  rw [Set.pair_comm e x, Set.insert_comm d x]
  exact collinear_insert_of_mem_affineSpan_pair hx
