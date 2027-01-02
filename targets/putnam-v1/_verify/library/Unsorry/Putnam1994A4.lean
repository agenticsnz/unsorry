import Mathlib

open Filter Topology

theorem putnam_1994_a4 (A B : Matrix (Fin 2) (Fin 2) ℤ)
  (ABinv : Nonempty (Invertible A) ∧
    Nonempty (Invertible (A + B)) ∧
    Nonempty (Invertible (A + 2 * B)) ∧
    Nonempty (Invertible (A + 3 * B)) ∧
    Nonempty (Invertible (A + 4 * B)))
  : Nonempty (Invertible (A + 5 * B)) := by
  have sign (M : Matrix (Fin 2) (Fin 2) ℤ) (h : Nonempty (Invertible M)) :
      M.det = 1 ∨ M.det = -1 := by
    obtain ⟨inst⟩ := h
    exact Int.isUnit_iff.mp (Matrix.isUnit_det_of_invertible M)
  obtain ⟨h0,h1,h2,_,h4⟩ := ABinv
  have e0 := sign _ h0
  have e1 := sign _ h1
  have e2 := sign _ h2
  have e4 := sign _ h4
  have b4 : 4 * B = B + B + B + B := by noncomm_ring
  have b5 : 5 * B = B + B + B + B + B := by noncomm_ring
  have four : (A + 4 * B).det =
      3 * A.det - 8 * (A+B).det + 6 * (A+2*B).det := by
    rw [b4, two_mul]
    simp only [Matrix.det_fin_two, Matrix.add_apply]
    ring
  have five : (A + 5 * B).det =
      6 * A.det - 15 * (A+B).det + 10 * (A+2*B).det := by
    rw [b5, two_mul]
    simp only [Matrix.det_fin_two, Matrix.add_apply]
    ring
  apply IsUnit.nonempty_invertible
  rw [Matrix.isUnit_iff_isUnit_det, Int.isUnit_iff]
  omega
