import Mathlib

theorem putnam_1962_a4 (f : ℝ → ℝ)
(a b : ℝ)
(hdiff : Differentiable ℝ f ∧ (Differentiable ℝ (deriv f)))
(hfabs : ∀ x ∈ Set.Icc a b, |f x| ≤ 1)
(hfppabs : ∀ x ∈ Set.Icc a b, |(iteratedDeriv 2 f) x| ≤ 1)
(hlen2 : b - a ≥ 2)
: ∀ x ∈ Set.Icc a b, |(iteratedDeriv 1 f) x| ≤ 2 := by
  have h1_eq : iteratedDeriv 1 f = deriv f := by
    ext t; simp [iteratedDeriv_succ, iteratedDeriv_zero]
  have h2_eq : iteratedDeriv 2 f = deriv (deriv f) := by
    ext t; simp [iteratedDeriv_succ, iteratedDeriv_zero]
  rw [h2_eq] at hfppabs
  rw [h1_eq]
  have htaylor : ∀ x ∈ Set.Icc a b, ∀ y ∈ Set.Icc a b,
      |f y - f x - (y - x) * deriv f x| ≤ (y - x) ^ 2 / 2 := by
    intro x hx y hy
    by_cases hxy : y = x
    · subst hxy; simp
    · let C : ℝ := (f y - f x - (y - x) * deriv f x) / (y - x) ^ 2
      let g : ℝ → ℝ := fun t => f t - f x - (t - x) * deriv f x - C * (t - x) ^ 2
      have hg_deriv : ∀ t : ℝ, HasDerivAt g (deriv f t - deriv f x - 2 * C * (t - x)) t := by
        intro t
        have hd1 : HasDerivAt f (deriv f t) t := (hdiff.1 t).hasDerivAt
        have hd2 : HasDerivAt (fun s => f s - f x) (deriv f t) t := hd1.sub_const (f x)
        have hd3 : HasDerivAt (fun s => (s - x) * deriv f x) (1 * deriv f x) t :=
          ((hasDerivAt_id t).sub_const x).mul_const (deriv f x)
        have hd4 : HasDerivAt (fun s => C * (s - x) ^ 2)
            (C * (2 * (t - x) ^ (2 - 1) * 1)) t :=
          (((hasDerivAt_id t).sub_const x).pow 2).const_mul C
        convert (hd2.sub hd3).sub hd4 using 1
        simp only [Nat.reduceSub, pow_one]; ring
      have hgp_deriv : ∀ t : ℝ, HasDerivAt (deriv g) (deriv (deriv f) t - 2 * C) t := by
        have hgp_eq : deriv g = fun t => deriv f t - deriv f x - 2 * C * (t - x) :=
          funext fun t => (hg_deriv t).deriv
        intro t
        rw [hgp_eq]
        have hd1 : HasDerivAt (fun s => deriv f s - deriv f x) (deriv (deriv f) t) t :=
          (hdiff.2 t).hasDerivAt.sub_const (deriv f x)
        have hd2 : HasDerivAt (fun s => 2 * C * (s - x)) (2 * C * 1) t :=
          ((hasDerivAt_id t).sub_const x).const_mul (2 * C)
        convert hd1.sub hd2 using 1
        ring
      have hgx : g x = 0 := by simp [g]
      have hgy : g y = 0 := by
        dsimp only [g, C]
        have hne : (y - x) ^ 2 ≠ 0 := pow_ne_zero 2 (sub_ne_zero.mpr hxy)
        rw [div_mul_cancel₀ _ hne]; ring
      have hgpx : deriv g x = 0 := by rw [(hg_deriv x).deriv]; ring
      have hcont_g : Continuous g := continuous_iff_continuousAt.mpr fun t =>
        (hg_deriv t).continuousAt
      have hcont_gp : Continuous (deriv g) := continuous_iff_continuousAt.mpr fun t =>
        (hgp_deriv t).continuousAt
      have hex_xi : ∃ ξ ∈ Set.Icc a b, deriv (deriv f) ξ = 2 * C := by
        rcases lt_or_gt_of_ne hxy with hlt | hgt
        · obtain ⟨c, hc, hgc⟩ := exists_deriv_eq_zero hlt hcont_g.continuousOn (hgy.trans hgx.symm)
          obtain ⟨ξ, hξ, hgξ⟩ := exists_deriv_eq_zero hc.2 hcont_gp.continuousOn
            (hgc.trans hgpx.symm)
          refine ⟨ξ, ⟨le_trans hy.1 (le_trans hc.1.le hξ.1.le),
            le_trans hξ.2.le hx.2⟩, ?_⟩
          have := (hgp_deriv ξ).deriv
          linarith
        · obtain ⟨c, hc, hgc⟩ := exists_deriv_eq_zero hgt hcont_g.continuousOn (hgx.trans hgy.symm)
          obtain ⟨ξ, hξ, hgξ⟩ := exists_deriv_eq_zero hc.1 hcont_gp.continuousOn
            (hgpx.trans hgc.symm)
          refine ⟨ξ, ⟨le_trans hx.1 hξ.1.le,
            le_trans hξ.2.le (le_trans hc.2.le hy.2)⟩, ?_⟩
          have := (hgp_deriv ξ).deriv
          linarith
      obtain ⟨ξ, hξ, hξeq⟩ := hex_xi
      have hC_abs : |C| ≤ 1 / 2 := by
        have h1 := hfppabs ξ hξ
        rw [hξeq, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)] at h1
        linarith
      have hmul := mul_le_mul_of_nonneg_right hC_abs (sq_nonneg (y - x))
      have hrew : |C| * (y - x) ^ 2 = |f y - f x - (y - x) * deriv f x| := by
        dsimp only [C]
        have hpos : 0 < (y - x) ^ 2 := sq_pos_of_ne_zero (sub_ne_zero.mpr hxy)
        rw [abs_div, abs_of_pos hpos, div_mul_cancel₀ _ hpos.ne']
      linarith
  intro x hx
  let u : ℝ := if x ≤ a + 2 then a else x - 2
  have hu_mem : u ∈ Set.Icc a b := by
    dsimp only [u]; split_ifs <;> constructor <;> linarith [hx.1, hx.2]
  have hu2_mem : u + 2 ∈ Set.Icc a b := by
    dsimp only [u]; split_ifs <;> constructor <;> linarith [hx.1, hx.2]
  have hu_le_x : u ≤ x := by dsimp only [u]; split_ifs <;> linarith [hx.1, hx.2]
  have hx_le_u2 : x ≤ u + 2 := by dsimp only [u]; split_ifs <;> linarith [hx.1, hx.2]
  have h1 := htaylor x hx u hu_mem
  have h2 := htaylor x hx (u + 2) hu2_mem
  have hfu := hfabs u hu_mem
  have hfu2 := hfabs (u + 2) hu2_mem
  rw [abs_le] at h1 h2 hfu hfu2 ⊢
  have hsq : (u - x) ^ 2 + (u + 2 - x) ^ 2 ≤ 4 := by nlinarith
  constructor <;> linarith
