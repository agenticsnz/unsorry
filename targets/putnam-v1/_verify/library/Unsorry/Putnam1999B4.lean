import Mathlib

open Filter Topology Metric

theorem putnam_1999_b4 (f : ℝ → ℝ)
(hf : ContDiff ℝ 3 f)
(hpos: ∀ n ≤ 3, ∀ x : ℝ, iteratedDeriv n f x > 0)
(hle : ∀ x : ℝ, iteratedDeriv 3 f x ≤ f x)
: ∀ x : ℝ, deriv f x < 2 * (f x) := by
  intro x
  have df : Differentiable ℝ f := hf.differentiable (by norm_num)
  have df' : Differentiable ℝ (deriv f) := by
    rw [← iteratedDeriv_one]
    exact hf.differentiable_iteratedDeriv 1 (by norm_num)
  have df'' : Differentiable ℝ (deriv (deriv f)) := by
    simpa only [iteratedDeriv_succ, iteratedDeriv_zero] using
      hf.differentiable_iteratedDeriv 2 (by norm_num)
  have hp (t : ℝ) : 0 < deriv f t := by
    simpa only [iteratedDeriv_one] using hpos 1 (by decide) t
  have mono := monotone_of_deriv_nonneg df (fun t => (hp t).le)
  let g (t : ℝ) := f t + (x-t-1) * deriv f t +
    ((x-t-1)^2 - 1) / 2 * deriv (deriv f) t + t / 2 * f x
  have dg (t : ℝ) : HasDerivAt g
      (((x-t-1)^2 - 1) / 2 * iteratedDeriv 3 f t + f x / 2) t := by
    have u := ((hasDerivAt_id' t).const_sub x).sub_const 1
    unfold g
    convert ((((df t).hasDerivAt.add (u.mul (df' t).hasDerivAt)).add
      ((((u.pow 2).sub_const 1).div_const 2).mul (df'' t).hasDerivAt)).add
      (((hasDerivAt_id' t).div_const 2).mul_const (f x))) using 1
    simp only [iteratedDeriv_succ, iteratedDeriv_zero, Pi.pow_apply]
    ring
  have mg : MonotoneOn g (Set.Iic x) := by
    apply monotoneOn_of_deriv_nonneg (convex_Iic _)
      (fun t _ => (dg t).continuousAt.continuousWithinAt)
      (fun t _ => (dg t).differentiableAt.differentiableWithinAt)
    intro t ht
    rw [(dg t).deriv]
    have h := (hle t).trans (mono (show t ∈ Set.Iic x from interior_subset ht))
    nlinarith [mul_nonneg (sq_nonneg (x-t-1)) (hpos 3 le_rfl t).le]
  have h := mg (a := x-2) (b := x) (Set.mem_Iic.mpr (by linarith))
    (Set.mem_Iic.mpr le_rfl) (by linarith)
  have h0 := hpos 0 (by decide) (x-2)
  rw [iteratedDeriv_zero] at h0
  dsimp [g] at h
  linarith [hp (x-2)]
