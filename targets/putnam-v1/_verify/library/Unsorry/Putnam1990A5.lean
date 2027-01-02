import Mathlib

open Filter Topology Nat
abbrev putnam_1990_a5_solution : Prop := False

theorem putnam_1990_a5 :
  putnam_1990_a5_solution ↔
  (∀ n ≥ 1, ∀ A B : Matrix (Fin n) (Fin n) ℝ,
    A * B * A * B = 0 → B * A * B * A = 0) := by
  unfold putnam_1990_a5_solution
  constructor
  · exact False.elim
  intro h
  let A : Matrix (Fin 3) (Fin 3) ℝ := !![0,0,0; 0,1,0; 0,0,1]
  let B : Matrix (Fin 3) (Fin 3) ℝ := !![0,1,0; 0,0,1; 0,0,0]
  have hz : A * B * A * B = 0 := by
    ext i j
    fin_cases i <;> fin_cases j <;> norm_num [A, B, Matrix.mul_apply, Fin.sum_univ_succ]
  have he := congrArg (fun M : Matrix (Fin 3) (Fin 3) ℝ => M 0 2) (h 3 (by decide) A B hz)
  norm_num [A, B, Matrix.mul_apply, Fin.sum_univ_succ] at he
  exact one_ne_zero (show (1 : ℝ) = 0 from he)
