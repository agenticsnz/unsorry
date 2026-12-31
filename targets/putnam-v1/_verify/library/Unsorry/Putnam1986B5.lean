import Mathlib

open  Real Equiv Polynomial Filter Topology MvPolynomial
abbrev putnam_1986_b5_solution : Prop := False

theorem putnam_1986_b5 (f : MvPolynomial (Fin 3) ℝ)
    (perms : Set (Set (MvPolynomial (Fin 3) ℝ)))
    (hf : f = (X 0) ^ 2 + (X 1) ^ 2 + (X 2) ^ 2 + (X 0) * (X 1) * (X 2))
    (hperms : perms = {{X 0, X 1, X 2}, {X 0, -X 1, -X 2}, {-X 0, X 1, -X 2}, {-X 0, -X 1, X 2}}) :
    putnam_1986_b5_solution ↔ (∀ pqr : Fin 3 → MvPolynomial (Fin 3) ℝ,
      (∀ xyz : Fin 3 → ℝ, MvPolynomial.eval (fun i ↦ MvPolynomial.eval xyz (pqr i)) f = MvPolynomial.eval xyz f) →
      ({pqr 0, pqr 1, pqr 2} ∈ perms)) := by
  subst f perms
  constructor
  · exact False.elim
  intro h
  -- The other root in the third coordinate preserves the quadratic.
  let p : Fin 3 → MvPolynomial (Fin 3) ℝ := ![X 0, X 1, -X 2 - X 0 * X 1]
  have he := h p (by
    intro xyz
    simp [p]
    ring)
  have hm : p 2 ∈ ({p 0, p 1, p 2} : Set (MvPolynomial (Fin 3) ℝ)) := by simp
  -- At (1,1,1) the new third coordinate is −2, unlike any signed variable.
  have hp : p 2 = -X 2 - X 0 * X 1 := rfl
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at he
  rcases he with he | he | he | he <;> rw [he] at hm <;>
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hm <;>
    rcases hm with hm | hm | hm <;>
    have hh := congrArg (MvPolynomial.eval (fun _ : Fin 3 => (1 : ℝ))) hm <;>
    norm_num [hp] at hh
