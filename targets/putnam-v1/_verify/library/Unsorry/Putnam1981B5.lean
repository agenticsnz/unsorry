import Mathlib

open Topology Filter Set Polynomial Function
abbrev putnam_1981_b5_solution : Prop := True

theorem putnam_1981_b5 (sumbits : List ℕ → ℤ)
(B : ℕ → ℤ)
(hsumbits : ∀ bits : List ℕ, sumbits bits = ∑ i : Fin bits.length, (bits[i] : ℤ))
(hB : ∀ n > 0, B n = sumbits (Nat.digits 2 n))
: (∃ q : ℚ, Real.exp (∑' n : Set.Ici 1, B n / ((n : ℝ) * ((n : ℝ) + 1))) = q) ↔ putnam_1981_b5_solution := by
  let f (n : ℕ) : ℝ := (B n : ℝ) / (n * ((n : ℝ) + 1))
  let S (n : ℕ) := ∑ i ∈ Finset.range n, f i
  let D (n : ℕ) : ℝ := harmonic (2 * n) - (harmonic n : ℝ)
  have prepend (a : ℕ) (l : List ℕ) : sumbits (a :: l) = a + sumbits l := by
    rw [hsumbits, hsumbits]
    simp [Fin.sum_univ_succ]
  have zero : f 0 = 0 := by simp [f]
  have nonneg (n : ℕ) : 0 ≤ f n := by
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · exact zero.ge
    have h : 0 ≤ B n := by
      rw [hB n hn, hsumbits]
      exact Finset.sum_nonneg fun _ _ => by positivity
    unfold f
    positivity
  -- Group the adjacent even and odd arguments of the binary digit sum.
  have pair (n : ℕ) : f (2 * n) + f (2 * n + 1) =
      f n / 2 + (↑(2 * n + 1 : ℕ) : ℝ)⁻¹ + (↑(2 * n + 2 : ℕ) : ℝ)⁻¹ -
        (↑(n + 1) : ℝ)⁻¹ := by
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · have h : B 1 = 1 := by
        rw [hB 1 one_pos, Nat.digits_of_lt 2 1 one_ne_zero (by decide), prepend, hsumbits]
        simp
      norm_num [f, h]
    have even : B (2 * n) = B n := by
      rw [hB _ (by omega), Nat.digits_base_mul (by decide) hn, prepend, hB _ hn]
      simp
    have odd : B (2 * n + 1) = 1 + B n := by
      rw [hB _ (by omega), Nat.add_comm, Nat.digits_add 2 (by decide) 1 n
        (by decide) (.inl one_ne_zero), prepend, hB _ hn]
      simp
    unfold f
    rw [even, odd]
    push_cast
    field_simp
    ring
  have recur (n : ℕ) : S (2 * n) = S n / 2 + D n := by
    induction n with
    | zero => simp [S, D]
    | succ n ih =>
      unfold S D at *
      rw [Nat.mul_succ, Finset.sum_range_succ, Finset.sum_range_succ, ih,
        Finset.sum_range_succ, harmonic_succ, harmonic_succ (2 * n), harmonic_succ n]
      push_cast
      have h := pair n
      push_cast at h
      rw [show 2 * (n : ℝ) + 1 + 1 = 2 * n + 2 by ring]
      linarith
  have h2 : Tendsto (fun n : ℕ => 2 * n) atTop atTop :=
    tendsto_atTop_mono (f := id) (by intro n; change n ≤ 2 * n; omega) tendsto_id
  have hd : Tendsto D atTop (𝓝 (Real.log 2)) := by
    have h := ((Real.tendsto_harmonic_sub_log.comp h2).sub
      Real.tendsto_harmonic_sub_log).add_const (Real.log 2)
    rw [sub_self, zero_add] at h
    apply h.congr'
    filter_upwards [eventually_gt_atTop 0] with n hn
    simp only [D, comp_apply, Nat.cast_mul, Nat.cast_ofNat,
      Real.log_mul (by norm_num : (2 : ℝ) ≠ 0) (by positivity : (n : ℝ) ≠ 0)]
    ring
  -- The recurrence bounds all dyadic partial sums, hence all partial sums.
  obtain ⟨C, hC⟩ := hd.bddAbove_range
  have bound (n : ℕ) : S (2 ^ n) ≤ 2 * C := by
    induction n with
    | zero =>
      have h : D 0 ≤ C := hC (mem_range_self 0)
      simp [D] at h
      simp [S, zero]
      linarith
    | succ n ih =>
      rw [pow_succ', recur]
      linarith [show D (2 ^ n) ≤ C from hC (mem_range_self _)]
  have hs : Summable f := by
    refine summable_of_sum_range_le nonneg (c := 2 * C) fun n => ?_
    exact le_trans (Finset.sum_le_sum_of_subset_of_nonneg
      (Finset.range_mono n.lt_two_pow_self.le)
      (fun i _ _ => nonneg i)) (bound n)
  have ht : Tendsto S atTop (𝓝 (∑' n, f n)) := hs.hasSum.tendsto_sum_nat
  have eq := tendsto_nhds_unique (ht.comp h2)
    (((ht.div_const 2).add hd).congr (fun n => (recur n).symm))
  have hsum : (∑' n, f n) = Real.log 2 + Real.log 2 := by linarith
  have sup : support f ⊆ Ici 1 := by
    intro n hn
    exact Nat.one_le_iff_ne_zero.mpr (fun h => hn (h.symm ▸ zero))
  refine iff_true_intro ⟨4, ?_⟩
  change Real.exp (∑' n : Ici 1, f n) = _
  rw [tsum_subtype_eq_of_support_subset sup, hsum, Real.exp_add,
    Real.exp_log (by norm_num : (0 : ℝ) < 2)]
  norm_num
