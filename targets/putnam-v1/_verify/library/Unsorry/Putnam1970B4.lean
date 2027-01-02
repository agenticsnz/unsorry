import Mathlib

open Metric Set EuclideanGeometry Filter Topology

theorem putnam_1970_b4 (x : ℝ → ℝ)
(hdiff : DifferentiableOn ℝ x (Set.Icc 0 1) ∧ DifferentiableOn ℝ (deriv x) (Set.Icc 0 1))
(hx : x 1 - x 0 = 1)
(hv : deriv x 0 = 0 ∧ deriv x 1 = 0)
(hs : ∀ t ∈ Set.Ioo 0 1, |deriv x t| ≤ 3/2)
: ∃ t ∈ Set.Icc 0 1, |(deriv (deriv x)) t| ≥ 9/2 := by
  by_contra! h
  have hD : Convex ℝ (Icc (0 : ℝ) 1) := convex_Icc _ _
  have h₀ : (0 : ℝ) ∈ Icc (0 : ℝ) 1 := by norm_num
  have h₁ : (1 : ℝ) ∈ Icc (0 : ℝ) 1 := by norm_num
  have hₐ : (1/3 : ℝ) ∈ Icc (0 : ℝ) 1 := by norm_num
  have hᵦ : (2/3 : ℝ) ∈ Icc (0 : ℝ) 1 := by norm_num
  have hbound (c d : ℝ) (hf : ∀ t ∈ Ioo (0 : ℝ) 1, deriv x t < 2*c*(t-d)) :
      StrictAntiOn (fun t => x t - c * (t-d)^2) (Icc (0 : ℝ) 1) := by
    apply strictAntiOn_of_deriv_neg hD
    · exact hdiff.1.continuousOn.sub (by fun_prop)
    intro t ht
    rw [interior_Icc] at ht
    have hx' := (hdiff.1.differentiableAt (Icc_mem_nhds ht.1 ht.2)).hasDerivAt
    have hg : HasDerivAt (fun u => c * (u-d)^2) (c*(2*(t-d))) t := by
      convert (((hasDerivAt_id' t).sub_const d).pow 2).const_mul c using 1
      norm_num
    have he : deriv (fun u => x u - c * (u-d)^2) t = deriv x t - c*(2*(t-d)) :=
      (hx'.sub hg).deriv
    rw [he]
    linarith [hf t ht]
  have hd := hdiff.2.mono (interior_subset (s := Icc (0 : ℝ) 1))
  have hl : ∀ t ∈ Ioo (0 : ℝ) 1, deriv x t < 2*(9/4)*(t-0) := by
    intro t ht
    have hv' := hD.image_sub_lt_mul_sub_of_deriv_lt hdiff.2.continuousOn hd
      (fun u hu => (abs_lt.mp (h u (interior_subset hu))).2)
      0 h₀ t (Ioo_subset_Icc_self ht) ht.1
    linarith [hv.1]
  have hr : ∀ t ∈ Ioo (0 : ℝ) 1, deriv x t < 2*(-9/4)*(t-1) := by
    intro t ht
    have hv' := hD.mul_sub_lt_image_sub_of_lt_deriv hdiff.2.continuousOn hd
      (fun u hu => (abs_lt.mp (h u (interior_subset hu))).1)
      t (Ioo_subset_Icc_self ht) 1 h₁ ht.2
    linarith [hv.2]
  have left := hbound _ _ hl h₀ hₐ (by norm_num)
  have right := hbound _ _ hr hᵦ h₁ (by norm_num)
  have middle := hD.image_sub_le_mul_sub_of_deriv_le hdiff.1.continuousOn
    (hdiff.1.mono interior_subset)
    (fun t ht => (abs_le.mp (hs t (by rwa [interior_Icc] at ht))).2)
    (1/3) hₐ (2/3) hᵦ (by norm_num)
  linarith
