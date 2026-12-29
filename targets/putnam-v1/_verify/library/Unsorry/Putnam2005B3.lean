import Mathlib

section

open Set

private lemma flatOnPositive (g : ℝ → ℝ) (h : ∀ x > 0, HasDerivAt g 0 x)
    {x : ℝ} (hx : 0 < x) : g x = g 1 :=
  isOpen_Ioi.is_const_of_deriv_eq_zero (convex_Ioi (0 : ℝ)).isPreconnected
    (fun y hy => (h y hy).differentiableAt.differentiableWithinAt)
    (fun y hy => (h y hy).deriv) hx (show (0 : ℝ) < 1 from zero_lt_one)

end

open Nat Set
abbrev putnam_2005_b3_solution : Set (ℝ → ℝ) := {f : ℝ → ℝ | ∃ᵉ (c > 0) (d > (0 : ℝ)), (d = 1 → c = 1) ∧ (Ioi 0).EqOn f (fun x ↦ c * x ^ d)}

theorem putnam_2005_b3 (f : ℝ → ℝ)
    (hf : ∀ x > 0, 0 < f x)
    (hf' : DifferentiableOn ℝ f (Ioi 0)) :
    (∃ a > 0, ∀ x > 0, deriv f (a / x) = x / f x) ↔ f ∈ putnam_2005_b3_solution := by
  constructor
  · rintro ⟨a, ha, h⟩
    have df (x : ℝ) (hx : 0 < x) : HasDerivAt f (deriv f x) x :=
      (hf'.differentiableAt (isOpen_Ioi.mem_nhds hx)).hasDerivAt
    have dx (x : ℝ) (hx : 0 < x) : deriv f x = (a / x) / f (a / x) := by
      have e := h (a / x) (by positivity)
      rwa [show a / (a / x) = x by field_simp] at e
    have prod (x : ℝ) (hx : 0 < x) : f x * f (a / x) = f 1 * f a := by
      have hz (y : ℝ) (hy : 0 < y) :
          HasDerivAt (fun t => f t * f (a / t)) 0 y := by
        have hay : 0 < a / y := by positivity
        have hfy := hf y hy
        have hfay := hf _ hay
        have dg := (hasDerivAt_const y a).div (hasDerivAt_id' y) hy.ne'
        have dh := (df y hy).mul ((df _ hay).comp y dg)
        convert dh using 1
        dsimp
        rw [dx y hy, h y hy]
        field_simp
        ring
      simpa only [div_one] using flatOnPositive _ hz hx
    let d := a / (f 1 * f a)
    have h1 := hf 1 zero_lt_one
    have hfa := hf a ha
    have hd : 0 < d := by unfold d; positivity
    have law (x : ℝ) (hx : 0 < x) : f x = f 1 * x ^ d := by
      have hz (y : ℝ) (hy : 0 < y) : HasDerivAt (fun t => f t / t ^ d) 0 y := by
        have hfy := hf y hy
        have hfay := hf (a / y) (by positivity)
        have hpow := Real.rpow_pos_of_pos hy d
        have dh := (df y hy).div (Real.hasDerivAt_rpow_const (Or.inl hy.ne')) hpow.ne'
        convert dh using 1
        dsimp
        rw [Real.rpow_sub_one hy.ne', dx y hy]
        apply Eq.symm
        apply div_eq_zero_iff.mpr
        left
        change _ - f y * (a / (f 1 * f a) * (y ^ d / y)) = 0
        rw [← prod y hy]
        field_simp
        ring
      apply (div_eq_iff (Real.rpow_pos_of_pos hx d).ne').mp
      simpa using flatOnPositive _ hz hx
    refine ⟨f 1, h1, d, hd, ?_, fun x hx => law x hx⟩
    intro hd1
    have eq := (div_eq_one_iff_eq (mul_pos h1 hfa).ne').mp hd1
    rw [law a ha, hd1, Real.rpow_one, ← mul_assoc] at eq
    have eq' : f 1 * f 1 = 1 := mul_right_cancel₀ ha.ne' (eq.symm.trans (one_mul a).symm)
    nlinarith
  · rintro ⟨c, hc, d, hd, h1, heq⟩
    obtain ⟨a, ha, hpow⟩ : ∃ a : ℝ, 0 < a ∧ a ^ (d - 1) = 1 / (c ^ 2 * d) := by
      by_cases h : d = 1
      · exact ⟨1, one_pos, by rw [h1 h, h]; norm_num⟩
      · have hp : 0 < 1 / (c ^ 2 * d) := by positivity
        refine ⟨(1 / (c ^ 2 * d)) ^ (d - 1)⁻¹, by positivity, ?_⟩
        rw [← Real.rpow_mul hp.le, inv_mul_cancel₀ (sub_ne_zero.mpr h), Real.rpow_one]
    refine ⟨a, ha, fun x hx => ?_⟩
    have hax : 0 < a / x := by positivity
    have der : HasDerivAt f (c * (d * (a / x) ^ (d - 1))) (a / x) := by
      apply (HasDerivAt.const_mul c (Real.hasDerivAt_rpow_const (Or.inl hax.ne'))).congr_of_eventuallyEq
      filter_upwards [isOpen_Ioi.mem_nhds (show a / x ∈ Ioi (0 : ℝ) from hax)] with y hy using heq hy
    have hxd := Real.rpow_pos_of_pos hx d
    rw [der.deriv, heq (show x ∈ Ioi (0 : ℝ) from hx)]
    dsimp
    rw [Real.div_rpow ha.le hx.le, hpow, Real.rpow_sub_one hx.ne']
    field_simp
