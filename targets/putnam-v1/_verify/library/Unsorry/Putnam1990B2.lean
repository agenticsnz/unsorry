import Mathlib

open Filter Topology Nat

theorem putnam_1990_b2 (x z : ℝ)
(P : ℕ → ℝ)
(xlt1 : |x| < 1)
(zgt1 : |z| > 1)
(hP : ∀ j ≥ 1, P j = (∏ i : Fin j, (1 - z * x ^ (i : ℕ))) / (∏ i : Set.Icc 1 j, (z - x ^ (i : ℕ))))
: 1 + (∑' j : Set.Ici 1, (1 + x ^ (j : ℕ)) * P j) = 0 := by
  let q (i : ℕ) := (1 - z * x^i) / (z - x^i)
  let T (n : ℕ) := ∏ i ∈ Finset.Icc 1 n, q i
  have step (n : ℕ) : T (n+1) = T n * q (n+1) :=
    Finset.prod_Icc_succ_top (by omega : 1 ≤ n+1) _
  have hz : z ≠ 0 := by intro h; norm_num [h] at zgt1
  have hne (i : ℕ) : z - x^i ≠ 0 := by
    intro h
    have h1 : |x^i| ≤ 1 := by rw [abs_pow]; exact pow_le_one₀ (abs_nonneg _) xlt1.le
    rw [← sub_eq_zero.mp h] at h1
    exact zgt1.not_ge h1
  have prod (n : ℕ) : P (n+1) = T n * ((1-z)/(z-x^(n+1))) := by
    have d (j : ℕ) : (∏ i : Set.Icc 1 j, (z - x ^ (i : ℕ))) =
        ∏ i ∈ Finset.Icc 1 j, (z - x^i) := by
      exact (Finset.prod_subtype (p := fun i => i ∈ Set.Icc 1 j) (Finset.Icc 1 j)
        (fun _ => Finset.mem_Icc) (fun i => z-x^i)).symm
    rw [hP (n+1) (by omega), d, Fin.prod_univ_eq_prod_range (fun i => 1 - z * x^i),
      Finset.prod_range_succ', Finset.prod_Icc_succ_top (by omega : 1 ≤ n+1)]
    unfold T q
    rw [Finset.prod_div_distrib, _root_.div_mul_div_comm, ← Finset.Ico_add_one_right_eq_Icc,
      Finset.prod_Ico_eq_prod_range, Finset.prod_Ico_eq_prod_range]
    simp [Nat.add_comm]
  have diff (n : ℕ) : (1+x^(n+1))*P (n+1) = T (n+1) - T n := by
    rw [prod, step]
    unfold q
    have := hne (n+1)
    field_simp
    ring
  -- Eventually the absolute quotient is bounded strictly below one.
  have hq : Tendsto q atTop (𝓝 (1/z)) := by
    have h := tendsto_pow_atTop_nhds_zero_of_abs_lt_one xlt1
    simpa using (tendsto_const_nhds (x := (1:ℝ)) |>.sub (h.const_mul z)).div
      ((tendsto_const_nhds (x := z)).sub h) (by simpa using hz)
  have lt : ‖1/z‖ < 1 := by
    rw [Real.norm_eq_abs, abs_div, abs_one, div_lt_one (by positivity)]
    exact zgt1
  obtain ⟨r,hl,hr⟩ := exists_between lt
  have hs : Summable T := by
    apply summable_of_ratio_norm_eventually_le hr
    filter_upwards [(hq.norm.comp (tendsto_add_atTop_nat 1)).eventually (gt_mem_nhds hl)]
      with n hn
    rw [step, norm_mul, mul_comm]
    exact mul_le_mul_of_nonneg_right hn.le (norm_nonneg _)
  let e : ℕ ≃ Set.Ici 1 :=
    { toFun := fun n => ⟨n+1, by simp⟩
      invFun := fun i => i.val-1
      left_inv := fun n => by simp
      right_inv := fun i => Subtype.ext (Nat.sub_add_cancel i.2) }
  rw [← e.tsum_eq (fun j : Set.Ici 1 => (1 + x ^ (j : ℕ)) * P j)]
  change 1 + (∑' n : ℕ, (1+x^(n+1))*P (n+1)) = 0
  simp_rw [diff]
  rw [((summable_nat_add_iff 1).mpr hs).tsum_sub hs]
  have tot := hs.tsum_eq_zero_add
  have first : T 0 = 1 := by simp [T]
  linarith
