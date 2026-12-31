import Mathlib.LinearAlgebra.Matrix.SemiringInverse
import Mathlib.LinearAlgebra.Matrix.Symmetric

open Matrix

theorem putnam_1986_b6 (n : ℕ)
(_npos : n > 0)
(F : Type*) [Field F]
(A B C D : Matrix (Fin n) (Fin n) F)
(hsymm : IsSymm (A * Bᵀ) ∧ IsSymm (C * Dᵀ))
(hid : A * Dᵀ - B * Cᵀ = 1)
: (Aᵀ * D - Cᵀ * B = 1) := by
  -- The three relations give a right inverse for the full block matrix.
  have hAB : B * Aᵀ = A * Bᵀ := by
    simpa only [transpose_mul, transpose_transpose] using hsymm.1.eq
  have hCD : D * Cᵀ = C * Dᵀ := by
    simpa only [transpose_mul, transpose_transpose] using hsymm.2.eq
  have hDA : D * Aᵀ - C * Bᵀ = 1 := by
    simpa only [transpose_sub, transpose_mul, transpose_transpose, transpose_one]
      using congrArg Matrix.transpose hid
  have h : fromBlocks A B C D * fromBlocks Dᵀ (-Bᵀ) (-Cᵀ) Aᵀ = 1 := by
    rw [fromBlocks_multiply, ← fromBlocks_one, fromBlocks_inj]
    simp only [mul_neg, ← sub_eq_add_neg, hid, hAB, hCD, sub_self, neg_add_cancel, true_and]
    rwa [add_comm, ← sub_eq_add_neg]
  -- Over a field the inverse is also a left inverse. Read off its lower right block.
  have h' := mul_eq_one_comm.mp h
  rw [fromBlocks_multiply, ← fromBlocks_one, fromBlocks_inj] at h'
  simpa only [neg_mul, add_comm, sub_eq_add_neg] using h'.2.2.2
