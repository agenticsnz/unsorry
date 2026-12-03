import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Linarith

/-- Two points in the unit square have first coordinates at most one unit apart. -/
theorem putnam_1966_b1_proj_x_coord_spread_le_one (n : ℕ)
    (L : ZMod n → (EuclideanSpace ℝ (Fin 2)))
    (hsq : ∀ i : ZMod n, L i 0 ∈ Set.Icc 0 1 ∧ L i 1 ∈ Set.Icc 0 1)
    (i j : ZMod n) : |L i 0 - L j 0| ≤ 1 := by
  apply abs_le.mpr
  constructor
  · linarith only [(hsq i).1.1, (hsq j).1.2]
  · linarith only [(hsq i).1.2, (hsq j).1.1]
