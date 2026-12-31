import Mathlib

section

open Set MeasureTheory Filter

private lemma centered72 (n : ℕ) :
    (∫ x in Icc (0 : ℝ) 1, |x - 1 / 2| ^ n) * (2 ^ n * (n + 1 : ℝ)) = 1 := by
  let F (x : ℝ) := |x - 1 / 2| ^ n
  have hc : Continuous F := by unfold F; fun_prop
  have lo : (0 : ℝ) ≤ 1 / 2 := by norm_num
  have hi : (1 : ℝ) / 2 ≤ 1 := by norm_num
  have L := integral_pow_abs_sub_uIoc (a := (1 : ℝ) / 2) (b := 0) n
  have R := integral_pow_abs_sub_uIoc (a := (1 : ℝ) / 2) (b := 1) n
  rw [uIoc_of_ge lo] at L
  rw [uIoc_of_le hi] at R
  have add := intervalIntegral.integral_add_adjacent_intervals (μ := volume)
    (hc.intervalIntegrable 0 (1 / 2)) (hc.intervalIntegrable (1 / 2) 1)
  rw [intervalIntegral.integral_of_le lo, intervalIntegral.integral_of_le hi,
    intervalIntegral.integral_of_le zero_le_one] at add
  unfold F at add
  rw [integral_Icc_eq_integral_Ioc, ← add, L, R]
  rw [show |(0 : ℝ) - 1 / 2| = 1 / 2 by norm_num, show |(1 : ℝ) - 1 / 2| = 1 / 2 by norm_num,
    div_pow, one_pow, pow_succ]
  field_simp
  ring

private lemma moment72 (n : ℕ) (f : ℝ → ℝ) (hf : IntegrableOn f (Icc 0 1))
    (h : ∀ i : ℕ, i < n → ∫ x in Icc 0 1, x ^ i * f x = 0)
    (hl : ∫ x in Icc 0 1, x ^ n * f x = 1) :
    ∫ x in Icc 0 1, (x - 1 / 2) ^ n * f x = 1 := by
  let c (i : ℕ) : ℝ := (- (1 / 2 : ℝ)) ^ (n - i) * n.choose i
  have expan (x : ℝ) : (x - 1 / 2) ^ n * f x =
      ∑ i ∈ Finset.range (n + 1), c i * (x ^ i * f x) := by
    rw [sub_eq_add_neg, add_pow, Finset.sum_mul]
    refine Finset.sum_congr rfl fun i _ => ?_
    unfold c
    ring
  have int (i : ℕ) : IntegrableOn (fun x => x ^ i * f x) (Icc 0 1) :=
    IntegrableOn.continuousOn_mul (by fun_prop) hf isCompact_Icc
  simp_rw [expan]
  rw [integral_finset_sum _ (fun i _ => (int i).const_mul (c i)),
    Finset.sum_range_succ, Finset.sum_eq_zero, zero_add, integral_const_mul, hl]
  · simp [c]
  · intro i hi
    rw [integral_const_mul, h i (Finset.mem_range.mp hi), mul_zero]

end

open EuclideanGeometry Filter Topology Set MeasureTheory

theorem putnam_1972_a6 (f : ℝ → ℝ)
(n : ℤ)
(hn : n ≥ 0)
(hfintegrable: IntegrableOn f (Icc 0 1))
(hfint : ∀ i ∈ Icc 0 (n-1), ∫ x in Icc 0 1, x^i*(f x) = 0)
(hfintlast : ∫ x in Icc 0 1, x^n*(f x) = 1)
: ∃ S, S ⊆ Icc (0 : ℝ) 1 ∧ MeasurableSet S ∧ volume S > 0 ∧ ∀ x ∈ S, |f x| ≥ 2^n * (n + 1) := by
  lift n to ℕ using hn
  simp only [zpow_natCast] at hfintlast
  rw [zpow_natCast, Int.cast_natCast]
  have h (i : ℕ) (hi : i < n) : ∫ x in Icc 0 1, x ^ i * f x = 0 := by
    simpa only [zpow_natCast] using hfint (i : ℤ) (by rw [mem_Icc]; omega)
  let μ := volume.restrict (Icc (0 : ℝ) 1)
  let C : ℝ := 2 ^ n * (n + 1 : ℝ)
  have hmeas : NullMeasurableSet {x | C ≤ |f x|} μ :=
    nullMeasurableSet_le aemeasurable_const hfintegrable.aestronglyMeasurable.aemeasurable.abs
  obtain ⟨S, hS, hm, he⟩ := hmeas.exists_measurable_subset_ae_eq
  refine ⟨S ∩ Icc 0 1, inter_subset_right, hm.inter measurableSet_Icc, ?_,
    fun x hx => hS hx.1⟩
  rw [← Measure.restrict_apply hm]
  change 0 < μ S
  by_contra! hzero
  have hlt : ∀ᵐ x ∂μ, |f x| < C := by
    have hs : ∀ᵐ x ∂μ, x ∉ S := by
      rw [ae_iff]
      simpa using nonpos_iff_eq_zero.mp hzero
    filter_upwards [he, hs] with x hx hn
    exact lt_of_not_ge fun hge => hn (Eq.mpr hx hge)
  let F (x : ℝ) := (x - 1 / 2) ^ n * f x
  let G (x : ℝ) := |x - 1 / 2| ^ n * C
  have hi : Integrable F μ :=
    IntegrableOn.continuousOn_mul (by fun_prop) hfintegrable isCompact_Icc
  have hj : Integrable G μ := (show Continuous G by unfold G; fun_prop).continuousOn.integrableOn_Icc
  have less : ∀ᵐ x ∂μ, F x < G x := by
    filter_upwards [hlt, μ.ae_ne (1 / 2)] with x hx hn
    calc
      F x ≤ |F x| := le_abs_self _
      _ = |x - 1 / 2| ^ n * |f x| := by unfold F; rw [abs_mul, abs_pow]
      _ < G x := mul_lt_mul_of_pos_left hx (pow_pos (abs_pos.mpr (sub_ne_zero.mpr hn)) n)
  have equal : ∫ x, F x ∂μ = ∫ x, G x ∂μ := by
    unfold F G μ C
    rw [moment72 n f hfintegrable h hfintlast, integral_mul_const, centered72]
  have heq := (integral_eq_iff_of_ae_le hi hj (less.mono fun _ h => h.le)).mp equal
  haveI : NeZero μ := by
    refine ⟨fun hz => ?_⟩
    have h1 : ∫ x, F x ∂μ = 1 := moment72 n f hfintegrable h hfintlast
    simp [hz] at h1
  obtain ⟨x, hx, hy⟩ := (less.and heq).exists
  exact hx.ne hy
