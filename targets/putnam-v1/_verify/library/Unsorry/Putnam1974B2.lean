import Mathlib

open Set Nat Polynomial Filter Topology

theorem putnam_1974_b2 (y : ℝ → ℝ)
(ycontdiff : ContDiff ℝ 1 y)
(limy : Tendsto (fun x : ℝ => (deriv y x)^2 + (y x)^3) atTop (𝓝 0))
: Tendsto y atTop (𝓝 0) ∧ Tendsto (deriv y) atTop (𝓝 0) := by
  have hy : Differentiable ℝ y := ycontdiff.differentiable one_ne_zero
  have hlim : Tendsto y atTop (𝓝 0) := by
    refine Metric.tendsto_nhds.mpr fun ε he => ?_
    obtain ⟨R, hR⟩ := eventually_atTop.1 (Metric.tendsto_nhds.mp limy
      (ε ^ 3 / 2) (by positivity))
    simp only [Real.dist_eq, sub_zero, abs_lt] at hR
    have lower (t : ℝ) (ht : R ≤ t) (h : y t ≤ -ε) :
        (-y t) ^ 3 / 2 < (deriv y t) ^ 2 := by
      have hpow := pow_le_pow_left₀ he.le (show ε ≤ -y t by linarith) 3
      linarith [(hR t ht).1]
    -- A negative tail would give a bounded function with slope bounded away from zero.
    have visit (u : ℝ) (hu : R ≤ u) : ∃ v ≥ u, -ε < y v := by
      by_contra! hn
      let g (t : ℝ) := (Real.sqrt (-y t))⁻¹
      let B := (Real.sqrt ε)⁻¹
      have hB : 0 < B := by unfold B; positivity
      have pos (t : ℝ) (ht : u ≤ t) : 0 < -y t := by linarith [hn t ht]
      have bounds (t : ℝ) (ht : u ≤ t) : 0 ≤ g t ∧ g t ≤ B :=
        ⟨inv_nonneg.mpr (Real.sqrt_nonneg _), inv_anti₀
          (Real.sqrt_pos.mpr he) (Real.sqrt_le_sqrt (by linarith [hn t ht]))⟩
      have diff (t : ℝ) (ht : u ≤ t) : HasDerivAt g
          (deriv y t / (2 * (Real.sqrt (-y t)) ^ 3)) t := by
        have hp := pos t ht
        have hs := Real.sqrt_pos.mpr hp
        convert (((hy t).hasDerivAt.neg.sqrt hp.ne').inv hs.ne') using 1
        simp only [Pi.neg_apply]
        field_simp
      have hu' : u < u + 4 * B := by linarith
      obtain ⟨t, ht, heq⟩ := exists_hasDerivAt_eq_slope g
        (fun t => deriv y t / (2 * (Real.sqrt (-y t)) ^ 3)) hu'
        (fun t ht => (diff t ht.1).continuousAt.continuousWithinAt)
        (fun t ht => diff t ht.1.le)
      have hp := pos t ht.1.le
      have hs := Real.sqrt_pos.mpr hp
      have hsmall : |deriv y t| ≤ (Real.sqrt (-y t)) ^ 3 / 2 := by
        have hslope : |deriv y t / (2 * (Real.sqrt (-y t)) ^ 3)| ≤ 1 / 4 := by
          rw [heq, abs_div, abs_of_pos (sub_pos.mpr hu'), div_le_iff₀ (sub_pos.mpr hu')]
          obtain ⟨ha, hb⟩ := bounds u le_rfl
          obtain ⟨hc, hd⟩ := bounds _ hu'.le
          exact abs_le.mpr ⟨by linarith, by linarith⟩
        rw [abs_div, abs_of_pos (by positivity : 0 < 2 * (Real.sqrt (-y t)) ^ 3),
          div_le_iff₀ (by positivity)] at hslope
        linarith
      have hsq := pow_le_pow_left₀ (abs_nonneg _) hsmall 2
      rw [sq_abs, div_pow, ← pow_mul, show 3 * 2 = 2 * 3 by decide, pow_mul,
        Real.sq_sqrt hp.le] at hsq
      linarith [lower t (hu.trans ht.1.le) (hn t ht.1.le), pow_pos hp 3]
    obtain ⟨a, ha, hya⟩ := visit R le_rfl
    refine eventually_atTop.2 ⟨a, fun x hx => ?_⟩
    rw [Real.dist_eq, sub_zero, abs_lt]
    constructor
    · by_contra! h
      obtain ⟨b, hb, hyb⟩ := visit x (ha.trans hx)
      obtain ⟨c, hc, hm⟩ := isCompact_Icc.exists_isMinOn
        (show (Icc a b).Nonempty from ⟨x, hx, hb⟩) hy.continuous.continuousOn
      have hyc : y c ≤ -ε := (hm (show x ∈ Icc a b from ⟨hx, hb⟩)).trans h
      have hac := hc.1.lt_of_ne (by rintro rfl; linarith)
      have hcb := hc.2.lt_of_ne (by rintro rfl; linarith)
      have hloc : IsLocalMin y c :=
        eventually_of_mem (Icc_mem_nhds hac hcb) fun _ hz => hm hz
      have hlow := lower c (ha.trans hc.1) hyc
      rw [hloc.deriv_eq_zero] at hlow
      linarith [pow_pos (show 0 < -y c by linarith) 3]
    · by_contra! h
      linarith [(hR x (ha.trans hx)).2, sq_nonneg (deriv y x),
        pow_le_pow_left₀ he.le h 3, pow_pos he 3]
  refine ⟨hlim, ?_⟩
  have sq : Tendsto (fun t => (deriv y t) ^ 2) atTop (𝓝 0) := by
    simpa using limy.sub (hlim.pow 3)
  rw [tendsto_zero_iff_norm_tendsto_zero]
  simpa [Real.norm_eq_abs, Real.sqrt_sq_eq_abs] using sq.sqrt
