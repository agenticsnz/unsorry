import Mathlib

open Polynomial
noncomputable abbrev putnam_1976_a4_solution : (ℝ → ℝ) × (ℝ → ℝ) := (fun r : ℝ => -1/(r + 1), fun r : ℝ => -(r + 1)/r)

theorem putnam_1976_a4 (a b c d : ℤ)
(r : ℝ)
(P Q: Polynomial ℚ)
(hP : P = X^3 + (C (a : ℚ))*X^2 + (C (b : ℚ))*X - (C 1) ∧ aeval r P = 0 ∧ Irreducible P)
(hQ : Q =  X^3 + (C (c : ℚ))*X^2 + (C (d : ℚ))*X + (C 1) ∧ aeval (r + 1) Q = 0)
: ∃ s : ℝ, aeval s P = 0 ∧ (s = putnam_1976_a4_solution.1 r ∨ s = putnam_1976_a4_solution.2 r) := by
  obtain ⟨hp, hr, hir⟩ := hP
  obtain ⟨hq, hqr⟩ := hQ
  have mp : P.Monic := by rw [hp]; monicity!
  have mq : Q.Monic := by rw [hq]; monicity!
  have cubicP : P.natDegree = 3 := by rw [hp]; compute_degree!
  have cubicQ : Q.natDegree = 3 := by rw [hq]; compute_degree!
  have hmin := minpoly.eq_of_irreducible_of_monic hir hr mp
  have root : aeval r (Q.comp (X + C 1)) = 0 := by
    rw [aeval_comp]
    simpa using hqr
  have eq : Q.comp (X + C 1) = P := by
    apply eq_of_monic_of_dvd_of_natDegree_le mp
    · exact mq.comp (monic_X_add_C _) (by rw [natDegree_X_add_C]; decide)
    · rw [hmin]
      exact minpoly.dvd ℚ r root
    · rw [natDegree_comp, cubicP, cubicQ, natDegree_X_add_C]
  have minus : aeval (-1 : ℝ) P = 1 := by
    rw [← eq, aeval_comp, hq]
    simp
  have hn : r + 1 ≠ 0 := by
    intro hz
    rw [show r = -1 by linarith, minus] at hr
    norm_num at hr
  have hab : (b : ℝ) = a - 3 := by
    simp [hp] at minus
    linarith
  refine ⟨-1 / (r + 1), ?_, Or.inl rfl⟩
  simp [hp] at hr ⊢
  rw [hab] at hr ⊢
  field_simp
  linear_combination -hr
