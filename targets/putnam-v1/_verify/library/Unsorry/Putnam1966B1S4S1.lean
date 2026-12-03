import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Data.ZMod.Basic

open scoped Fin.NatCast

/-- A cyclic shift preserves the sum of the second coordinates, including the empty sum. -/
theorem putnam_1966_b1_proj_y_telescope (n : ℕ) (L : ZMod n → EuclideanSpace ℝ (Fin 2)) :
    ∑ i : Fin n, (L (i + 1) 1 - L i 1) = 0 := by
  cases n with
  | zero => simp
  | succ k =>
    rw [Finset.sum_sub_distrib, sub_eq_zero]
    let vertices : Fin (k + 1) → EuclideanSpace ℝ (Fin 2) := L
    change (∑ i : Fin (k + 1), vertices ((i.val : Fin (k + 1)) + 1) 1) =
      ∑ i : Fin (k + 1), vertices (i.val : Fin (k + 1)) 1
    simp only [Fin.cast_val_eq_self]
    exact Equiv.sum_comp (Equiv.addRight (1 : Fin (k + 1))) (fun i => vertices i 1)
