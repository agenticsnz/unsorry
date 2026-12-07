import Mathlib

/-!
Goal `brualdi-ch14-33` (Brualdi, Chapter 14, Exercise 33):
A permutation `σ` and its inverse `σ⁻¹` have identical cycle type.
-/

theorem brualdi_ch14_33 {α : Type*} [Fintype α] [DecidableEq α] (σ : Equiv.Perm α) :
    σ.cycleType = σ⁻¹.cycleType :=
  (Equiv.Perm.cycleType_inv σ).symm
