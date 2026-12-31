import Mathlib

open Topology Filter
abbrev putnam_1992_a2_solution : ℝ := 1992

theorem putnam_1992_a2 (C : ℝ → ℝ)
(hC : C = fun α ↦ taylorCoeffWithin (fun x ↦ (1 + x) ^ α) 1992 Set.univ 0)
: (∫ y in (0)..1, C (-y - 1) * ∑ k ∈ Finset.Icc (1 : ℕ) 1992, 1 / (y + k) = putnam_1992_a2_solution) := by
  let P (n : ℕ) (y : ℝ) := ∏ k ∈ Finset.Icc 1 n, (y + (k : ℝ))
  let S (n : ℕ) (y : ℝ) := ∑ k ∈ Finset.Icc 1 n, 1 / (y + (k : ℝ))
  have step (n : ℕ) : P (n+1) = fun y => P n y * (y + (↑(n+1 : ℕ) : ℝ)) := by
    funext y
    exact Finset.prod_Icc_succ_top (by omega : 1 ≤ n+1) _
  have high (n : ℕ) (y x : ℝ) (hx : 0 < 1+x) :
      iteratedDeriv n (fun t : ℝ => (1+t)^(-y-1)) x =
      (-1 : ℝ)^n * P n y * (1+x)^(-y-1-n) := by
    induction n generalizing x with
    | zero => simp [P]
    | succ n ih =>
      have he : iteratedDeriv n (fun t : ℝ => (1+t)^(-y-1)) =ᶠ[𝓝 x]
          fun t => (-1 : ℝ)^n * P n y * (1+t)^(-y-1-n) := by
        filter_upwards [lt_mem_nhds (show -1 < x by linarith)] with t ht
        exact ih t (by linarith)
      have hd := ((((hasDerivAt_id' x).const_add (1 : ℝ)).rpow_const
        (p := -y-1-n) (Or.inl hx.ne')).const_mul ((-1 : ℝ)^n * P n y))
      rw [iteratedDeriv_succ, he.deriv_eq, hd.deriv, step, pow_succ]
      push_cast
      rw [show -y - 1 - n - 1 = -y - 1 - (n + 1 : ℝ) by ring]
      ring
  have dp (n : ℕ) (x : ℝ) (hx : 0 ≤ x) :
      HasDerivAt (P n) (P n x * S n x) x := by
    induction n with
    | zero => simpa [P, S] using (hasDerivAt_const x (1 : ℝ))
    | succ n ih =>
      have h : x + (↑(n+1 : ℕ) : ℝ) ≠ 0 := by positivity
      have hs : S (n+1) x = S n x + 1 / (x + (↑(n+1 : ℕ) : ℝ)) :=
        Finset.sum_Icc_succ_top (by omega : 1 ≤ n+1) _
      rw [step, hs]
      convert ih.mul ((hasDerivAt_id' x).add_const (↑(n+1 : ℕ) : ℝ)) using 1
      field_simp
  have h0 (n : ℕ) : P n 0 = (n.factorial : ℝ) := by
    induction n with
    | zero => simp [P]
    | succ n ih => rw [step, Nat.factorial_succ]; simp [ih, mul_comm]
  have h1 (n : ℕ) : P n 1 = ((n+1).factorial : ℝ) := by
    induction n with
    | zero => simp [P]
    | succ n ih => simp only [step n, Nat.factorial_succ (n+1), ih]; push_cast; ring
  have value (n : ℕ) (hn : Even n) :
      (∫ y in (0 : ℝ)..1, taylorCoeffWithin (fun x => (1+x)^(-y-1)) n Set.univ 0 * S n y) = n := by
    let g (y : ℝ) := taylorCoeffWithin (fun x => (1+x)^(-y-1)) n Set.univ 0 * S n y
    have coeff (y : ℝ) : g y = (n.factorial : ℝ)⁻¹ * P n y * S n y := by
      simp [g, taylorCoeffWithin, iteratedDerivWithin_univ, high n y 0 (by norm_num),
        hn.neg_one_pow]
    have hg (y : ℝ) (hy : y ∈ Set.uIcc (0 : ℝ) 1) :
        HasDerivAt (fun z => (n.factorial : ℝ)⁻¹ * P n z) (g y) y := by
      rw [Set.uIcc_of_le zero_le_one] at hy
      rw [coeff, mul_assoc]
      exact (dp n y hy.1).const_mul _
    have hc : ContinuousOn g (Set.uIcc 0 1) := by
      rw [funext coeff]
      refine (continuousOn_const.mul ?_).mul ?_
      · intro y hy
        rw [Set.uIcc_of_le zero_le_one] at hy
        exact (dp n y hy.1).continuousAt.continuousWithinAt
      · unfold S
        apply continuousOn_finset_sum
        intro k hk
        refine continuousOn_const.div (continuousOn_id.add continuousOn_const) ?_
        intro y hy
        rw [Set.uIcc_of_le zero_le_one] at hy
        have hk' := (Finset.mem_Icc.mp hk).1
        have := hy.1
        change y + (k : ℝ) ≠ 0
        positivity
    change (∫ y in (0 : ℝ)..1, g y) = _
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hg hc.intervalIntegrable,
      h1, h0, Nat.factorial_succ]
    have h : (n.factorial : ℝ) ≠ 0 := by positivity
    push_cast
    field_simp
    ring
  rw [hC]
  exact (value 1992 (by decide)).trans (by norm_num [putnam_1992_a2_solution])
