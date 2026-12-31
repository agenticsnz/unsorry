import Mathlib

open BigOperators Real Nat Topology Rat

private noncomputable def g_amc (x : ℝ) : ℝ :=
  Real.log x / (2 : ℝ) ^ x

private lemma g_amc_continuousOn {a b : ℝ} (ha : 0 < a) :
    ContinuousOn g_amc (Set.Icc a b) := by
  unfold g_amc
  apply ContinuousOn.div
  · exact Real.continuousOn_log.mono (fun x hx => ne_of_gt (lt_of_lt_of_le ha hx.1))
  · exact (continuous_const.rpow continuous_id (fun _ => Or.inl (by norm_num))).continuousOn
  · intro x _
    exact ne_of_gt (Real.rpow_pos_of_pos (by norm_num) x)

private lemma g_amc_hasDerivAt {t : ℝ} (ht : 0 < t) :
    HasDerivAt g_amc
      ((t⁻¹ * (2 : ℝ) ^ t - Real.log t * ((2 : ℝ) ^ t * Real.log 2)) / ((2 : ℝ) ^ t) ^ 2) t := by
  have hlog : HasDerivAt Real.log t⁻¹ t := Real.hasDerivAt_log (ne_of_gt ht)
  have hpow : HasDerivAt (fun x : ℝ => (2 : ℝ) ^ x) ((2 : ℝ) ^ t * Real.log 2) t := by
    have hfun : (fun x : ℝ => (2 : ℝ) ^ x) = fun x : ℝ => Real.exp (Real.log 2 * x) := by
      ext x
      exact Real.rpow_def_of_pos (by norm_num) x
    rw [hfun]
    have hlin : HasDerivAt (fun x : ℝ => Real.log 2 * x) (Real.log 2 * 1) t :=
      (hasDerivAt_id t).const_mul (Real.log 2)
    have hcomp := (Real.hasDerivAt_exp (Real.log 2 * t)).comp t hlin
    have hval : Real.exp (Real.log 2 * t) * (Real.log 2 * 1) = (2 : ℝ) ^ t * Real.log 2 := by
      rw [← Real.rpow_def_of_pos (by norm_num) t]
      ring
    rwa [hval] at hcomp
  exact hlog.div hpow (ne_of_gt (Real.rpow_pos_of_pos (by norm_num) t))

private lemma g_amc_deriv_zero_eq {t : ℝ} (ht : 0 < t) (hd : deriv g_amc t = 0) :
    t * Real.log t * Real.log 2 = 1 := by
  have hderiv := (g_amc_hasDerivAt ht).deriv
  rw [hd] at hderiv
  have h2t : (0 : ℝ) < (2 : ℝ) ^ t := Real.rpow_pos_of_pos (by norm_num) t
  have hnum : t⁻¹ * (2 : ℝ) ^ t - Real.log t * ((2 : ℝ) ^ t * Real.log 2) = 0 := by
    have hsq : ((2 : ℝ) ^ t) ^ 2 ≠ 0 := by positivity
    exact (div_eq_zero_iff.mp hderiv.symm).resolve_right hsq
  have hfac : (2 : ℝ) ^ t * (t⁻¹ - Real.log t * Real.log 2) = 0 := by
    linear_combination hnum
  have hinv : t⁻¹ - Real.log t * Real.log 2 = 0 :=
    (mul_eq_zero.mp hfac).resolve_left (ne_of_gt h2t)
  have ht0 : t ≠ 0 := ne_of_gt ht
  have hmul : t * (t⁻¹ - Real.log t * Real.log 2) = 0 := by rw [hinv, mul_zero]
  rw [mul_sub, mul_inv_cancel₀ ht0] at hmul
  linarith

private lemma not_three_eq_g_amc {a b c : ℝ} (ha : 1 < a) (hab : a < b) (hbc : b < c)
    (h1 : g_amc a = g_amc b) (h2 : g_amc b = g_amc c) : False := by
  have ha0 : 0 < a := by linarith
  have hb0 : 0 < b := by linarith
  rcases exists_deriv_eq_zero hab (g_amc_continuousOn ha0) h1 with ⟨u, ⟨hau, hub⟩, hdu⟩
  rcases exists_deriv_eq_zero hbc (g_amc_continuousOn hb0) h2 with ⟨v, ⟨hbv, _⟩, hdv⟩
  have hu1 : 1 < u := lt_trans ha hau
  have huv : u < v := lt_trans hub hbv
  have hu_eq := g_amc_deriv_zero_eq (by linarith) hdu
  have hv_eq := g_amc_deriv_zero_eq (by linarith) hdv
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hlogu : 0 < Real.log u := Real.log_pos hu1
  have hloguv : Real.log u < Real.log v := Real.log_lt_log (by linarith) huv
  have hprod : u * Real.log u < v * Real.log v := by
    nlinarith
  nlinarith

theorem amc12b_2021_p21 (S : Finset ℝ)
  (h₀ : ∀ x : ℝ, x ∈ S ↔ 0 < x ∧ x ^ (2 : ℝ) ^ Real.sqrt 2 = Real.sqrt 2 ^ (2 : ℝ) ^ x) :
  (↑2 ≤ ∑ k ∈ S, k) ∧ (∑ k ∈ S, k) < 6 := by
  have hsqrt2_pos : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr (by norm_num)
  have hsqrt2_gt1 : 1 < Real.sqrt 2 := by
    rw [Real.lt_sqrt (by norm_num)]
    norm_num
  have hsqrt2_lt2 : Real.sqrt 2 < 2 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  have hmem_iff : ∀ x : ℝ, x ∈ S ↔ 0 < x ∧ g_amc x = g_amc (Real.sqrt 2) := by
    intro x
    rw [h₀ x]
    constructor
    · rintro ⟨hx, heq⟩
      refine ⟨hx, ?_⟩
      have hlog := congrArg Real.log heq
      rw [Real.log_rpow hx, Real.log_rpow hsqrt2_pos] at hlog
      unfold g_amc
      have h2x : (2 : ℝ) ^ x ≠ 0 := ne_of_gt (Real.rpow_pos_of_pos (by norm_num) x)
      have h2s : (2 : ℝ) ^ Real.sqrt 2 ≠ 0 :=
        ne_of_gt (Real.rpow_pos_of_pos (by norm_num) (Real.sqrt 2))
      rw [div_eq_div_iff h2x h2s]
      linarith
    · rintro ⟨hx, hg⟩
      refine ⟨hx, ?_⟩
      have h2x : (2 : ℝ) ^ x ≠ 0 := ne_of_gt (Real.rpow_pos_of_pos (by norm_num) x)
      have h2s : (2 : ℝ) ^ Real.sqrt 2 ≠ 0 :=
        ne_of_gt (Real.rpow_pos_of_pos (by norm_num) (Real.sqrt 2))
      unfold g_amc at hg
      rw [div_eq_div_iff h2x h2s] at hg
      have hlhs : 0 < x ^ (2 : ℝ) ^ Real.sqrt 2 := Real.rpow_pos_of_pos hx _
      have hrhs : 0 < Real.sqrt 2 ^ (2 : ℝ) ^ x := Real.rpow_pos_of_pos hsqrt2_pos _
      apply Real.log_injOn_pos hlhs hrhs
      rw [Real.log_rpow hx, Real.log_rpow hsqrt2_pos]
      linarith
  have hlog2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hgs : g_amc (Real.sqrt 2) = Real.log 2 / (2 * (2 : ℝ) ^ Real.sqrt 2) := by
    unfold g_amc
    rw [Real.log_sqrt (by norm_num)]
    ring
  have hg2_val : g_amc 2 = Real.log 2 / 4 := by
    unfold g_amc
    have h22 : (2 : ℝ) ^ (2 : ℝ) = 4 := by
      rw [show (2 : ℝ) = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
      norm_num
    rw [h22]
  have hg4_val : g_amc 4 = Real.log 2 / 8 := by
    unfold g_amc
    have h24 : (2 : ℝ) ^ (4 : ℝ) = 16 := by
      rw [show (4 : ℝ) = ((4 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
      norm_num
    have hlog4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
      rw [show (4 : ℝ) = (2 : ℝ) ^ (2 : ℕ) by norm_num, Real.log_pow]
      norm_num
    rw [h24, hlog4]
    ring
  have h2pow_gt : 2 < (2 : ℝ) ^ Real.sqrt 2 := by
    calc (2 : ℝ) = (2 : ℝ) ^ (1 : ℝ) := (Real.rpow_one 2).symm
      _ < (2 : ℝ) ^ Real.sqrt 2 :=
        Real.rpow_lt_rpow_of_exponent_lt (by norm_num) hsqrt2_gt1
  have h2pow_lt : (2 : ℝ) ^ Real.sqrt 2 < 4 := by
    calc (2 : ℝ) ^ Real.sqrt 2 < (2 : ℝ) ^ (2 : ℝ) :=
          Real.rpow_lt_rpow_of_exponent_lt (by norm_num) hsqrt2_lt2
      _ = 4 := by
          rw [show (2 : ℝ) = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast]
          norm_num
  have hgs_lt_g2 : g_amc (Real.sqrt 2) < g_amc 2 := by
    rw [hgs, hg2_val]
    exact div_lt_div_of_pos_left hlog2 (by norm_num) (by linarith)
  have hg4_lt_gs : g_amc 4 < g_amc (Real.sqrt 2) := by
    rw [hgs, hg4_val]
    exact div_lt_div_of_pos_left hlog2 (by linarith) (by linarith)
  have hivt := intermediate_value_Icc' (by norm_num : (2 : ℝ) ≤ 4) (g_amc_continuousOn (by norm_num))
  rcases hivt ⟨le_of_lt hg4_lt_gs, le_of_lt hgs_lt_g2⟩ with ⟨x₂, ⟨hx2_ge, hx2_le⟩, hgx2⟩
  have hx2_gt2 : 2 < x₂ := by
    rcases lt_or_eq_of_le hx2_ge with hlt | rfl
    · exact hlt
    · linarith
  have hx2_lt4 : x₂ < 4 := by
    rcases lt_or_eq_of_le hx2_le with hlt | rfl
    · exact hlt
    · linarith
  have hS_eq : S = {Real.sqrt 2, x₂} := by
    ext y
    simp only [Finset.mem_insert, Finset.mem_singleton]
    constructor
    · intro hy
      rw [hmem_iff] at hy
      by_contra hne
      push_neg at hne
      have hy_gt1 : 1 < y := by
        by_contra hle
        push_neg at hle
        have hlogy : Real.log y ≤ 0 := Real.log_nonpos (le_of_lt hy.1) hle
        have hgy_le : g_amc y ≤ 0 :=
          div_nonpos_of_nonpos_of_nonneg hlogy (le_of_lt (Real.rpow_pos_of_pos (by norm_num) y))
        have hgs_pos : 0 < g_amc (Real.sqrt 2) := by
          rw [hgs]
          exact div_pos hlog2 (by linarith)
        linarith [hy.2]
      have hs_lt_x2 : Real.sqrt 2 < x₂ := lt_trans hsqrt2_lt2 hx2_gt2
      rcases lt_or_gt_of_ne hne.1 with hy_lt_s | hs_lt_y
      · exact not_three_eq_g_amc hy_gt1 hy_lt_s hs_lt_x2 hy.2 hgx2.symm
      · rcases lt_or_gt_of_ne hne.2 with hy_lt_x2 | hx2_lt_y
        · exact not_three_eq_g_amc hsqrt2_gt1 hs_lt_y hy_lt_x2 hy.2.symm (hy.2.trans hgx2.symm)
        · exact not_three_eq_g_amc hsqrt2_gt1 hs_lt_x2 hx2_lt_y hgx2.symm (hgx2.trans hy.2.symm)
    · rintro (rfl | rfl)
      · exact (hmem_iff (Real.sqrt 2)).mpr ⟨hsqrt2_pos, rfl⟩
      · exact (hmem_iff y).mpr ⟨by linarith, hgx2⟩
  have hne : Real.sqrt 2 ≠ x₂ := ne_of_lt (lt_trans hsqrt2_lt2 hx2_gt2)
  rw [hS_eq, Finset.sum_pair hne]
  constructor <;> linarith
