import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Data.ZMod.Basic

open scoped Fin.NatCast

/-- Cyclically shifting the vertices leaves the sum of their first coordinates unchanged. -/
theorem putnam_1966_b1_proj_x_signed_telescope (n : ℕ) (hn : n ≥ 3)
    (L : ZMod n → (EuclideanSpace ℝ (Fin 2))) :
    ∑ i : Fin n, (L (i + 1) 0 - L i 0) = 0 := by
  cases n with
  | zero => omega
  | succ k =>
    rw [Finset.sum_sub_distrib, sub_eq_zero]
    let vertices : Fin (k + 1) → EuclideanSpace ℝ (Fin 2) := L
    change (∑ i : Fin (k + 1), vertices ((i.val : Fin (k + 1)) + 1) 0) =
      ∑ i : Fin (k + 1), vertices (i.val : Fin (k + 1)) 0
    simp only [Fin.cast_val_eq_self]
    exact Equiv.sum_comp (Equiv.addRight (1 : Fin (k + 1))) (fun i => vertices i 0)
