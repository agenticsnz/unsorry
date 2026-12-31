import Mathlib

open Nat Set
noncomputable abbrev putnam_2005_b1_solution : MvPolynomial (Fin 2) ℝ := (MvPolynomial.X 1 - 2 * MvPolynomial.X 0) * (MvPolynomial.X 1 - 2 * MvPolynomial.X 0 - 1)

theorem putnam_2005_b1 : putnam_2005_b1_solution ≠ 0 ∧ ∀ a : ℝ, MvPolynomial.eval (fun n : Fin 2 => if (n = 0) then (Int.floor a : ℝ) else (Int.floor (2 * a))) putnam_2005_b1_solution = 0 := by
  constructor
  · intro h
    have e := congrArg (MvPolynomial.eval (fun i : Fin 2 => if i = 0 then (0 : ℝ) else 2)) h
    norm_num [putnam_2005_b1_solution] at e
  · intro a
    have h₀ : 2 * ⌊a⌋ ≤ ⌊2 * a⌋ := by
      apply Int.le_floor.mpr
      push_cast
      linarith [Int.floor_le a]
    have h₁ : ⌊2 * a⌋ < 2 * ⌊a⌋ + 2 := by
      apply Int.floor_lt.mpr
      push_cast
      linarith [Int.lt_floor_add_one a]
    have h : ⌊2 * a⌋ = 2 * ⌊a⌋ ∨ ⌊2 * a⌋ = 2 * ⌊a⌋ + 1 := by omega
    rcases h with e | e <;> norm_num [putnam_2005_b1_solution, e]
