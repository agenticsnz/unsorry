import Mathlib

open Filter Topology Metric
noncomputable abbrev putnam_1999_a4_solution : ℝ := 9/32

theorem putnam_1999_a4 : Tendsto (fun i => ∑ m ∈ Finset.range i, ∑' n : ℕ, (((m + 1)^2*(n+1))/(3^(m + 1) * ((n+1)*3^(m + 1) + (m + 1)*3^(n+1))) : ℝ)) atTop (𝓝 putnam_1999_a4_solution) := by
  let a (i : ℕ) := ((i : ℝ) + 1) / 3^(i+1)
  have ha : HasSum a (3/4) := by
    have h := hasSum_coe_mul_geometric_of_norm_lt_one
      (r := (1/3 : ℝ)) (by norm_num)
    have h' := (hasSum_nat_add_iff (f := fun n : ℕ => (n : ℝ) * (1/3 : ℝ)^n)
      (g := 3/4) 1).2 (by norm_num at h ⊢; exact h)
    simpa only [a, Nat.cast_add, Nat.cast_one, one_div, inv_pow, one_mul, div_eq_mul_inv] using h'
  have hpos : 0 ≤ a := fun i => by change 0 ≤ a i; unfold a; positivity
  let f (p : ℕ × ℕ) : ℝ := ((p.1 + 1)^2*(p.2+1)) /
    (3^(p.1 + 1) * ((p.2+1)*3^(p.1 + 1) + (p.1 + 1)*3^(p.2+1)))
  have hsym (p : ℕ × ℕ) : f p + f p.swap = a p.1 * a p.2 := by
    rcases p with ⟨i,j⟩
    simp only [f, a, Prod.swap]
    rw [add_comm (((i : ℝ) + 1) * 3^(j+1)) (((j : ℝ) + 1) * 3^(i+1))]
    field_simp
    ring
  have hprod := ha.summable.mul_of_nonneg ha.summable hpos hpos
  have hn (p : ℕ × ℕ) : 0 ≤ f p := by unfold f; positivity
  have hf : Summable f := hprod.of_nonneg_of_le hn fun p => by
    rw [← hsym]
    exact le_add_of_nonneg_right (hn _)
  have he : (∑' p, f p) + (∑' p, f p) = (3/4 : ℝ) * (3/4) := by
    calc
      _ = ∑' p, (f p + f p.swap) := by
        rw [hf.tsum_add hf.prod_symm]
        exact congrArg ((∑' p, f p) + ·) ((Equiv.prodComm ℕ ℕ).tsum_eq f).symm
      _ = ∑' p : ℕ × ℕ, a p.1 * a p.2 := tsum_congr hsym
      _ = _ := by
        rw [hprod.tsum_prod]
        simp only [tsum_mul_left, tsum_mul_right, ha.tsum_eq]
  have hs : HasSum (fun m => ∑' n, f (m,n)) putnam_1999_a4_solution := by
    apply hf.prod.hasSum_iff.mpr
    rw [← hf.tsum_prod]
    unfold putnam_1999_a4_solution
    linarith
  exact hs.tendsto_sum_nat
