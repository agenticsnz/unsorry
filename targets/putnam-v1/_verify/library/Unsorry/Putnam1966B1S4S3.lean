import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Data.ZMod.Defs

/-- The difference between two vertical coordinates in the unit square is at most one. -/
theorem putnam_1966_b1_proj_y_range_le_one (n : ℕ) (L : ZMod n → EuclideanSpace ℝ (Fin 2))
    (hsq : ∀ i : ZMod n, L i 0 ∈ Set.Icc 0 1 ∧ L i 1 ∈ Set.Icc 0 1)
    (i j : ZMod n) : L i 1 - L j 1 ≤ 1 := by
  exact (sub_le_self _ (hsq j).2.1).trans (hsq i).2.2
