import Mathlib

open Topology Filter Nat Function Polynomial
abbrev putnam_1992_b5_solution : Prop := False

theorem putnam_1992_b5 (D : ℕ → ℚ)
  (hD : ∀ n, D n = Matrix.det (fun i j : Fin (n - 1) ↦ ite (i = j) ((i : ℕ) + 3 : ℚ) 1)) :
  putnam_1992_b5_solution ↔ (Bornology.IsBounded {x | ∃ n ≥ 2, D n / factorial n = x}) := by
  have fac (k : ℕ) : (∏ i ∈ Finset.range k, ((i:ℚ)+2)) = (k+1).factorial := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [Finset.prod_range_succ, ih, Nat.factorial_succ (k+1)]
      push_cast
      ring
  have eval (k : ℕ) : D (k+1) / (k+1).factorial =
      ∑ i ∈ Finset.range (k+1), (1:ℚ)/(i+1) := by
    let d (i : Fin k) : ℚ := i.val + 2
    let u (i : Fin k) := 1 / d i
    let v (_ : Fin k) : ℚ := 1
    let A : Matrix (Fin k) (Fin k) ℚ :=
      fun i j => if i = j then (i.val:ℚ)+3 else 1
    -- Factor the diagonal matrix on the left, leaving a rank-one perturbation.
    have factor : A = Matrix.diagonal d *
        (1 + Matrix.replicateCol Unit u * Matrix.replicateRow Unit v) := by
      ext i j
      rw [Matrix.diagonal_mul, Matrix.add_apply, Matrix.one_apply, Matrix.mul_apply]
      simp only [Fintype.sum_unique, Matrix.replicateCol_apply, Matrix.replicateRow_apply]
      have di : d i ≠ 0 := by unfold d; positivity
      have scale : d i * u i = 1 := by unfold u; rw [mul_one_div_cancel di]
      change (if i = j then (i.val:ℚ)+3 else 1) =
        d i * ((if i = j then 1 else 0) + u i * 1)
      rw [mul_one, mul_add, scale]
      unfold d
      split <;> ring
    have dp : (∏ i, d i) = ((k+1).factorial : ℚ) := by
      rw [← fac, ← Fin.prod_univ_eq_prod_range]
    have dot : v ⬝ᵥ u = ∑ i ∈ Finset.range k, (1:ℚ)/(i+2) := by
      rw [← Fin.sum_univ_eq_sum_range]
      simp [dotProduct, v, u, d]
    rw [hD]
    change A.det / ((k+1).factorial:ℚ) = _
    rw [factor, Matrix.det_mul, Matrix.det_diagonal, dp,
      Matrix.det_one_add_replicateCol_mul_replicateRow, dot, mul_div_cancel_left₀ _ (by positivity),
      Finset.sum_range_succ']
    push_cast
    simp only [show ∀ x : ℚ, x+1+1 = x+2 by intro x; ring]
    norm_num
    ring
  change False ↔ _
  refine iff_of_false id ?_
  intro bound
  obtain ⟨b,hb⟩ := bound.exists_norm_le
  obtain ⟨n, hn, hlarge⟩ := ((eventually_ge_atTop (2:ℕ)).and
    (Real.tendsto_sum_range_one_div_nat_succ_atTop.eventually (eventually_gt_atTop (b:ℝ)))).exists
  have le : ‖D n / n.factorial‖ ≤ b := hb _ ⟨n,hn,rfl⟩
  obtain _ | k := n
  · omega
  rw [eval k, ← Rat.norm_cast_real, Real.norm_eq_abs] at le
  push_cast at le
  exact hlarge.not_ge ((le_abs_self _).trans le)
