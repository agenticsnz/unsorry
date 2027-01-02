import Mathlib

open Nat Set MeasureTheory Topology Filter
abbrev putnam_1973_b4_solution : ℝ → ℝ := (fun x => x)

private lemma from_zero_nonneg (G : ℝ → ℝ) (d : Differentiable ℝ G)
    (z : G 0 = 0) (h : ∀ t : ℝ, 0 ≤ t → 0 ≤ deriv G t) {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ G x := by
  have mono : MonotoneOn G (Ici 0) :=
    monotoneOn_of_deriv_nonneg (convex_Ici _) d.continuous.continuousOn d.differentiableOn
      (fun t ht => h t (interior_subset ht))
  have p := mono (mem_Ici.mpr le_rfl) (mem_Ici.mpr hx) hx
  rwa [z] at p

private lemma primitive_deriv {f : ℝ → ℝ} (hc : Continuous f) (x : ℝ) :
    HasDerivAt (fun u => ∫ t in (0 : ℝ)..u, f t) (f x) x :=
  intervalIntegral.integral_hasDerivAt_right (hc.intervalIntegrable _ _)
    (hc.stronglyMeasurableAtFilter _ _) hc.continuousAt

theorem putnam_1973_b4 (f : ℝ → ℝ)
(hprop : (ℝ → ℝ) → Prop)
(hprop_def : hprop = fun g => ContDiff ℝ 1 g ∧ (∀ x : ℝ, 0 < deriv g x ∧ deriv g x ≤ 1) ∧ g 0 = 0)
(hf : hprop f)
: (∫ x in Icc 0 1, f x)^2 ≥ ∫ x in Icc 0 1, (f x)^3 ∧ (hprop putnam_1973_b4_solution ∧ (∫ x in Icc 0 1, putnam_1973_b4_solution x)^2 = ∫ x in Icc 0 1, (putnam_1973_b4_solution x)^3) := by
  rw [hprop_def] at hf ⊢
  obtain ⟨hc, bounds, zero⟩ := hf
  have df : Differentiable ℝ f := hc.differentiable (by norm_num)
  have pos {x : ℝ} (hx : 0 ≤ x) : 0 ≤ f x :=
    from_zero_nonneg f df zero (fun t _ => (bounds t).1.le) hx
  let F (u : ℝ) := ∫ t in (0 : ℝ)..u, f t
  let K (u : ℝ) := ∫ t in (0 : ℝ)..u, (f t)^3
  have dF (x : ℝ) : HasDerivAt F (f x) x := primitive_deriv hc.continuous x
  have dK (x : ℝ) : HasDerivAt K (f x ^ 3) x := primitive_deriv (hc.continuous.pow 3) x
  have dF' : Differentiable ℝ F := fun x => (dF x).differentiableAt
  have dK' : Differentiable ℝ K := fun x => (dK x).differentiableAt
  have bound (x : ℝ) (hx : 0 ≤ x) : 0 ≤ 2 * F x - f x ^ 2 := by
    refine from_zero_nonneg (fun t => 2 * F t - f t ^ 2)
      ((dF'.const_mul 2).sub (df.pow 2)) (by simp [F, zero]) ?_ hx
    intro t ht
    rw [(((dF t).const_mul 2).fun_sub ((df t).hasDerivAt.fun_pow 2)).deriv]
    norm_num
    nlinarith [mul_nonneg (pos ht) (sub_nonneg.mpr (bounds t).2)]
  have main : 0 ≤ F 1 ^ 2 - K 1 := by
    refine from_zero_nonneg (fun t => F t ^ 2 - K t)
      ((dF'.pow 2).sub dK') (by simp [F, K]) ?_ zero_le_one
    intro t ht
    rw [(((dF t).fun_pow 2).fun_sub (dK t)).deriv]
    norm_num
    nlinarith [mul_nonneg (bound t ht) (pos ht)]
  simp only [integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le
    (by norm_num : (0 : ℝ) ≤ 1)]
  refine ⟨sub_nonneg.mp main, ?_, ?_⟩
  · exact ⟨contDiff_id, fun x => by simp [deriv_id''], trivial⟩
  · unfold putnam_1973_b4_solution
    rw [integral_id, integral_pow]
    norm_num
