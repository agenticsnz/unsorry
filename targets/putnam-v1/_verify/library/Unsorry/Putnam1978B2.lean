import Mathlib

open Set Real
abbrev putnam_1978_b2_solution : ℚ := 7 / 4

theorem putnam_1978_b2 : (∑' i : ℕ+, ∑' j : ℕ+, (1 : ℚ) / (i ^ 2 * j + 2 * i * j + i * j ^ 2) = putnam_1978_b2_solution) := by
  -- A positive rational series with a telescoping real image and a rational limit
  -- converges to that limit in the original rational topology.
  have telescope (u : ℕ+ → ℚ) (q : ℚ) (F : ℕ → ℝ)
      (pos : ∀ n, 0 ≤ (u (Nat.succPNat n) : ℝ))
      (eq : ∀ n, (u (Nat.succPNat n) : ℝ) = F n - F (n+1))
      (init : F 0 = q) (lim : Filter.Tendsto F Filter.atTop (nhds 0)) :
      ∑' i, u i = q := by
    apply HasSum.tsum_eq
    rw [← Equiv.pnatEquivNat.symm.hasSum_iff]
    change HasSum (fun i : ℕ => u (Nat.succPNat i)) q
    have h : HasSum (fun i : ℕ => (u (Nat.succPNat i) : ℝ)) (q:ℝ) := by
      rw [hasSum_iff_tendsto_nat_of_nonneg pos]
      have partials (m : ℕ) : (∑ i ∈ Finset.range m, (u (Nat.succPNat i) : ℝ)) = F 0 - F m := by
        induction m with
        | zero => simp
        | succ m ih =>
          rw [Finset.sum_range_succ, ih, eq]
          ring
      simp only [partials, init]
      simpa using (tendsto_const_nhds (x := (q:ℝ))).sub lim
    unfold HasSum at *
    apply Rat.isEmbedding_coe_real.tendsto_nhds_iff.mpr
    simpa only [Function.comp_def, Rat.cast_sum] using h
  let a (j : ℕ) := (1:ℝ)/(j+1)
  let H (m : ℕ) := ∑ j ∈ Finset.range m, a j
  let h (m : ℕ) := ∑ j ∈ Finset.range m, (1:ℚ)/(j+1)
  have ch (m) : (h m : ℝ) = H m := by simp [h,H,a]
  have step (m) : H (m+1) = H m + a m := Finset.sum_range_succ _ _
  have lim : Filter.Tendsto a Filter.atTop (nhds 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  let term (i j : ℕ+) := (1 : ℚ) / (i ^ 2 * j + 2 * i * j + i * j ^ 2)
  let row (i : ℕ+) := h (i.val+2) / ((i.val:ℚ)*(i.val+2))
  have inner (i : ℕ+) : (∑' j, term i j) = row i := by
    let k := i.val + 2
    let R (n : ℕ) := ∑ j ∈ Finset.range k, a (n+j)
    let d := (i.val:ℝ)*(i.val+2)
    have hi : 0 < i.val := i.property
    have shift (n : ℕ) : R n = H (n+k) - H n := by
      unfold R H
      conv_rhs => lhs; rw [Finset.sum_range_add]
      rw [add_sub_cancel_left]
    have cast (n : ℕ) : (term i (Nat.succPNat n) : ℝ) =
        1 / ((i.val:ℝ)^2*(n+1) + 2*i.val*(n+1) + i.val*(n+1)^2) := by
      unfold term
      push_cast
      simp only [Nat.succPNat_coe, Nat.cast_succ]
    apply telescope (term i) (row i) (fun n => R n/d)
    · intro n
      rw [cast]
      positivity
    · intro n
      rw [cast, shift, shift, show n+1+k = n+k+1 by omega, step (n+k), step n]
      unfold a d k
      push_cast
      field_simp
      ring
    · simp [row, R, d, k, ch, H]
    · have z : Filter.Tendsto R Filter.atTop (nhds 0) := by
        have e := tendsto_finset_sum (Finset.range k)
          (fun j _ => lim.comp (Filter.tendsto_add_atTop_nat j))
        simpa only [Function.comp_def, Finset.sum_const_zero, R] using e
      simpa using z.div_const d
  -- The remaining series telescopes again, with vanishing harmonic means at the upper end.
  let b (n : ℕ) := H (n+1)/((n:ℝ)+1)
  have blim : Filter.Tendsto b Filter.atTop (nhds 0) := by
    have e := lim.cesaro.comp (Filter.tendsto_add_atTop_nat 1)
    simpa only [Function.comp_def, Nat.cast_add, Nat.cast_one, b, H, div_eq_mul_inv, mul_comm] using e
  let F (n : ℕ) := (b n + b (n+1) + a n + (a n + a (n+1))/2)/2
  change (∑' i, ∑' j, term i j) = _
  simp_rw [inner]
  have cast (n : ℕ) : (row (Nat.succPNat n) : ℝ) =
      H (n+1+2) / (((n:ℝ)+1)*((n:ℝ)+1+2)) := by
    unfold row
    rw [Rat.cast_div, ch]
    push_cast
    simp only [Nat.succPNat_coe, Nat.cast_succ]
  apply telescope row (7/4) F
  · intro n
    rw [cast]
    unfold H a
    positivity
  · intro n
    rw [cast]
    unfold F b
    rw [show n+1+2 = n+1+1+1 by omega, step (n+1+1), step (n+1)]
    unfold a
    push_cast
    field_simp
    ring
  · norm_num [F,b,H,a,Finset.sum_range_succ]
  · have b' : Filter.Tendsto (fun n => b (n+1)) Filter.atTop (nhds 0) :=
      blim.comp (Filter.tendsto_add_atTop_nat 1)
    have a' : Filter.Tendsto (fun n => a (n+1)) Filter.atTop (nhds 0) :=
      lim.comp (Filter.tendsto_add_atTop_nat 1)
    simpa only [F,add_zero,zero_div] using
      ((((blim.add b').add lim).add ((lim.add a').div_const 2)).div_const 2)
