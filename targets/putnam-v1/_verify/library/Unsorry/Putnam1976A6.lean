import Mathlib

open Polynomial

theorem putnam_1976_a6 (f : ℝ → ℝ)
(hfdiff : ContDiff ℝ 2 f)
(hfbd : ∀ x : ℝ, |f x| ≤ 1)
(hf0 : (f 0)^2 + (deriv f 0)^2 = 4)
: ∃ y : ℝ, (f y) + (iteratedDeriv 2 f y) = 0 := by
  let H (x : ℝ) := Real.cos x * deriv f x + Real.sin x * f x
  have df : Differentiable ℝ f := hfdiff.differentiable (by norm_num)
  have ddf : Differentiable ℝ (deriv f) := by
    simpa using hfdiff.differentiable_iteratedDeriv 1 (by norm_num)
  have dH (x : ℝ) :
      HasDerivAt H (Real.cos x * (f x + iteratedDeriv 2 f x)) x := by
    have eq : iteratedDeriv 2 f = deriv (deriv f) := by
      rw [show 2 = 1+1 by rfl, iteratedDeriv_succ, iteratedDeriv_one]
    rw [eq]
    convert ((Real.hasDerivAt_cos x).mul (ddf x).hasDerivAt).add
      ((Real.hasDerivAt_sin x).mul (df x).hasDerivAt) using 1
    ring
  -- The square at zero exceeds both endpoint values.
  have bound (x : ℝ) : (f x)^2 ≤ 1 := by
    have h := abs_le.mp (hfbd x)
    nlinarith [h.1,h.2]
  have big : 1 < H 0 ^ 2 := by
    simp only [H, Real.cos_zero, one_mul, Real.sin_zero, zero_mul, add_zero]
    linarith [bound 0]
  let t := Real.pi/2
  have ht : 0 < t := Real.pi_div_two_pos
  have l : H (-t)^2 ≤ 1 := by
    simpa [H,t,Real.cos_neg,Real.sin_neg] using bound (-t)
  have r : H t^2 ≤ 1 := by
    simpa [H,t] using bound t
  have h0 : (0:ℝ) ∈ Set.Icc (-t) t := ⟨neg_nonpos.mpr ht.le, ht.le⟩
  have hc : Continuous H := continuous_iff_continuousAt.mpr fun x => (dH x).continuousAt
  obtain ⟨y,hy,hm⟩ := isCompact_Icc.exists_isMaxOn
    (show (Set.Icc (-t) t).Nonempty from ⟨0,h0⟩) (hc.pow 2).continuousOn
  have high : 1 < H y^2 := big.trans_le (hm h0)
  have left : -t < y := hy.1.lt_of_ne fun h => high.not_ge (h ▸ l)
  have right : y < t := hy.2.lt_of_ne fun h => high.not_ge (h.symm ▸ r)
  have localMax := hm.isLocalMax (Icc_mem_nhds left right)
  have zero := localMax.hasDerivAt_eq_zero ((dH y).pow 2)
  have hn : H y ≠ 0 := by intro h; rw [h] at high; norm_num at high
  have cos := Real.cos_pos_of_mem_Ioo (x := y) ⟨left,right⟩
  refine ⟨y,?_⟩
  by_contra ne
  exact (mul_ne_zero (mul_ne_zero (by norm_num) (pow_ne_zero _ hn))
    (mul_ne_zero cos.ne' ne)) zero
