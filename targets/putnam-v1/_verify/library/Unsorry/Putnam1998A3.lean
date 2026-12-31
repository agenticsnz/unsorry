import Mathlib

theorem putnam_1998_a3 (f : ℝ → ℝ)
(hf : ContDiff ℝ 3 f)
: ∃ a : ℝ, (f a) * (deriv f a) * (iteratedDeriv 2 f a) * (iteratedDeriv 3 f a) ≥ 0 := by
  by_contra! h
  have neg (x : ℝ) : f x * deriv f x * deriv (deriv f) x * deriv (deriv (deriv f)) x < 0 := by
    have hn := h x
    rw [iteratedDeriv_succ (n := 2), iteratedDeriv_succ (n := 1), iteratedDeriv_one] at hn
    exact hn
  have nz (x : ℝ) : f x ≠ 0 ∧ deriv f x ≠ 0 ∧ deriv (deriv f) x ≠ 0 ∧
      deriv (deriv (deriv f)) x ≠ 0 := by
    have hh := (neg x).ne
    simp only [ne_eq, mul_eq_zero, not_or] at hh
    exact ⟨hh.1.1.1, hh.1.1.2, hh.1.2, hh.2⟩
  -- A positive concave function on the whole line cannot have nonzero
  -- slope at zero: its tangent would reach zero somewhere.
  have curvature (g : ℝ → ℝ) (hg : Differentiable ℝ g)
      (hg' : Differentiable ℝ (deriv g)) (hc : Continuous (deriv (deriv g)))
      (h0 : ∀ x, g x ≠ 0) (h1 : deriv g 0 ≠ 0) (h2 : ∀ x, deriv (deriv g) x ≠ 0) :
      0 ≤ g 0 * deriv (deriv g) 0 := by
    by_contra! hb
    have sign (x : ℝ) : 0 < g 0 * g x := by
      by_contra! he
      obtain ⟨y, hy⟩ := intermediate_value_univ x 0 (continuous_const.mul hg.continuous)
        (show (0 : ℝ) ∈ Set.Icc (g 0 * g x) (g 0 * g 0) from ⟨he, mul_self_nonneg _⟩)
      exact (mul_ne_zero (h0 0) (h0 y)) hy
    have drop : StrictAnti (fun x => g 0 * deriv g x) := by
      apply strictAnti_of_deriv_neg
      intro x
      rw [deriv_const_mul _ (hg' x)]
      by_contra! he
      obtain ⟨y, hy⟩ := intermediate_value_univ 0 x (continuous_const.mul hc)
        (show (0 : ℝ) ∈ Set.Icc (g 0 * deriv (deriv g) 0) (g 0 * deriv (deriv g) x)
          from ⟨hb.le, he⟩)
      exact (mul_ne_zero (h0 0) (h2 y)) hy
    let z := -g 0 / deriv g 0
    have hz : deriv g 0 * z = -g 0 := by unfold z; field_simp
    have hn : z ≠ 0 := div_ne_zero (neg_ne_zero.mpr (h0 0)) h1
    have bound : g 0 * (g z - g 0) ≤ g 0 * deriv g 0 * z := by
      rcases hn.lt_or_gt with hz' | hz'
      · obtain ⟨t, ht, ht'⟩ := exists_deriv_eq_slope g hz' hg.continuous.continuousOn
          hg.differentiableOn
        have he := (eq_div_iff (sub_ne_zero.mpr hz'.ne')).mp ht'
        have hl : g 0 * deriv g 0 ≤ g 0 * deriv g t := (drop ht.2).le
        linarith [congrArg (g 0 * ·) he, mul_le_mul_of_nonpos_right hl hz'.le]
      · obtain ⟨t, ht, ht'⟩ := exists_deriv_eq_slope g hz' hg.continuous.continuousOn
          hg.differentiableOn
        have he := (eq_div_iff (sub_ne_zero.mpr hz'.ne')).mp ht'
        have hl : g 0 * deriv g t ≤ g 0 * deriv g 0 := (drop ht.1).le
        linarith [congrArg (g 0 * ·) he, mul_le_mul_of_nonneg_right hl hz'.le]
    rw [mul_assoc, hz] at bound
    linarith [sign z]
  have hd : ContDiff ℝ 2 (deriv f) := hf.deriv'
  have he : ContDiff ℝ 1 (deriv (deriv f)) := hd.deriv'
  have u := curvature f (hf.differentiable (by norm_num)) (hd.differentiable (by norm_num))
    he.continuous (fun x => (nz x).1) (nz 0).2.1 (fun x => (nz x).2.2.1)
  have v := curvature (deriv f) (hd.differentiable (by norm_num)) (he.differentiable one_ne_zero)
    he.continuous_deriv_one (fun x => (nz x).2.1) (nz 0).2.2.1 (fun x => (nz x).2.2.2)
  linarith [mul_nonneg u v, neg 0]
