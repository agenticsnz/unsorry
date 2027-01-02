import Mathlib

open Filter Topology Bornology Set

theorem putnam_1997_b2 (f g : ℝ → ℝ)
(hg : ∀ x : ℝ, g x ≥ 0)
(hfderiv1 : ContDiff ℝ 1 f)
(hfderiv2 : Differentiable ℝ (deriv f))
(hfg : ∀ x : ℝ, f x + iteratedDeriv 2 f x = -x * g x * deriv f x)
: IsBounded (range (fun x => |f x|)) := by
  have df := hfderiv1.differentiable one_ne_zero
  let e (x : ℝ) := f x ^ 2 + deriv f x ^ 2
  have de : Differentiable ℝ e := (df.pow 2).add (hfderiv2.pow 2)
  have he (x : ℝ) : deriv e x = -x * (2 * g x * deriv f x ^ 2) := by
    have h := ((df x).hasDerivAt.pow 2).add ((hfderiv2 x).hasDerivAt.pow 2)
    have h₀ : f x + deriv (deriv f) x = -x * g x * deriv f x := by
      simpa only [iteratedDeriv_succ, iteratedDeriv_zero] using hfg x
    change deriv (f ^ 2 + deriv f ^ 2) x = _
    rw [h.deriv]
    norm_num
    linear_combination 2 * deriv f x * h₀
  have bound (x : ℝ) : e x ≤ e 0 := by
    rcases le_total x 0 with hx | hx
    · have inc : MonotoneOn e (Iic 0) := by
        apply monotoneOn_of_deriv_nonneg (convex_Iic _) de.continuous.continuousOn
          de.differentiableOn
        intro t ht
        rw [he]
        exact mul_nonneg (neg_nonneg.mpr (mem_Iic.mp (interior_subset ht)))
          (mul_nonneg (mul_nonneg (by norm_num) (hg t)) (sq_nonneg _))
      exact inc hx (mem_Iic.mpr le_rfl) hx
    · have dec : AntitoneOn e (Ici 0) := by
        apply antitoneOn_of_deriv_nonpos (convex_Ici _) de.continuous.continuousOn
          de.differentiableOn
        intro t ht
        rw [he]
        exact mul_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr (mem_Ici.mp (interior_subset ht)))
          (mul_nonneg (mul_nonneg (by norm_num) (hg t)) (sq_nonneg _))
      exact dec (mem_Ici.mpr le_rfl) hx hx
  apply isBounded_iff_forall_norm_le.mpr
  refine ⟨e 0 + 1, ?_⟩
  rintro _ ⟨x, rfl⟩
  rw [Real.norm_eq_abs, abs_abs]
  have hx := bound x
  unfold e at hx ⊢
  nlinarith [sq_nonneg (deriv f x), sq_nonneg (|f x| - 1), sq_abs (f x),
    sq_nonneg (f 0), sq_nonneg (deriv f 0)]
