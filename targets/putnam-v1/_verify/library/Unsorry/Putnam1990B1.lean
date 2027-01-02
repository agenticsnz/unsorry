import Mathlib

open Filter Topology Nat
abbrev putnam_1990_b1_solution : Set (ℝ → ℝ) := {fun x : ℝ => (Real.sqrt 1990) * Real.exp x, fun x : ℝ => -(Real.sqrt 1990) * Real.exp x}

theorem putnam_1990_b1 (P : (ℝ → ℝ) → Prop)
    (P_def : ∀ f, P f ↔ ∀ x,
      (f x) ^ 2 = (∫ t in (0 : ℝ)..x, (f t) ^ 2 + (deriv f t) ^ 2) + 1990)
    (f : ℝ → ℝ) :
    (ContDiff ℝ 1 f ∧ P f) ↔ f ∈ putnam_1990_b1_solution := by
  rw [P_def]
  let F (g : ℝ → ℝ) (t : ℝ) := (g t) ^ 2 + (deriv g t) ^ 2
  have cont (g : ℝ → ℝ) (h : ContDiff ℝ 1 g) : Continuous (F g) :=
    (h.continuous.pow 2).add (h.continuous_deriv_one.pow 2)
  have derivSq (g : ℝ → ℝ) (h : ContDiff ℝ 1 g) (x : ℝ) :
      HasDerivAt (fun y => g y ^ 2) (2 * g x * deriv g x) x := by
    simpa using ((h.differentiable one_ne_zero x).hasDerivAt.pow 2)
  constructor
  · rintro ⟨hc, he⟩
    have hz : f 0 ^ 2 = 1990 := by simpa using he 0
    have eq : (fun x => f x ^ 2) = (fun x => (∫ t in (0 : ℝ)..x, F f t) + 1990) := funext he
    have diff (x : ℝ) : deriv f x = f x := by
      have h1 := derivSq f hc x
      rw [eq] at h1
      have h2 := (intervalIntegral.integral_hasDerivAt_right
        ((cont f hc).intervalIntegrable 0 x)
        (cont f hc).aestronglyMeasurable.stronglyMeasurableAtFilter
        (cont f hc).continuousAt).add_const 1990
      have h3 : 2 * f x * deriv f x = F f x := h1.unique h2
      unfold F at h3
      apply sub_eq_zero.mp
      apply sq_eq_zero_iff.mp
      nlinarith
    -- The integrating factor makes the product constant.
    let g (x : ℝ) := f x * Real.exp (-x)
    have dg (x : ℝ) : HasDerivAt g 0 x := by
      have h := ((hc.differentiable one_ne_zero x).hasDerivAt.mul (hasDerivAt_id' x).neg.exp)
      rw [diff] at h
      convert h using 1
      ring
    have form : f = fun x => f 0 * Real.exp x := by
      funext x
      have h := is_const_of_deriv_eq_zero (fun t => (dg t).differentiableAt)
        (fun t => (dg t).deriv) x 0
      simpa [g, Real.exp_neg, ← mul_assoc, (Real.exp_pos x).ne'] using
        congrArg (· * Real.exp x) h
    have cases : f 0 = Real.sqrt 1990 ∨ f 0 = -Real.sqrt 1990 :=
      sq_eq_sq_iff_eq_or_eq_neg.mp (hz.trans (Real.sq_sqrt (by norm_num)).symm)
    rcases cases with h | h
    · rw [h] at form
      exact Or.inl form
    · rw [h] at form
      exact Or.inr form
  · have verify (a : ℝ) (ha : a ^ 2 = 1990) :
        ContDiff ℝ 1 (fun x => a * Real.exp x) ∧
        ∀ x : ℝ, (a * Real.exp x) ^ 2 =
          (∫ t in (0 : ℝ)..x, F (fun y => a * Real.exp y) t) + 1990 := by
      let g (x : ℝ) := a * Real.exp x
      have hc : ContDiff ℝ 1 g := by unfold g; fun_prop
      refine ⟨hc, fun x => ?_⟩
      have hd (t : ℝ) : deriv g t = g t := ((Real.hasDerivAt_exp t).const_mul a).deriv
      have hh (t : ℝ) : HasDerivAt (fun u => g u ^ 2) (F g t) t := by
        have he : F g t = 2 * g t * deriv g t := by unfold F; rw [hd]; ring
        rw [he]
        exact derivSq g hc t
      have hi := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ => hh t)
        ((cont g hc).intervalIntegrable 0 x)
      change g x ^ 2 = (∫ t in (0 : ℝ)..x, F g t) + 1990
      rw [hi, show g 0 ^ 2 = 1990 by simpa [g] using ha]
      ring
    rintro (rfl | rfl)
    · exact verify _ (Real.sq_sqrt (by norm_num))
    · exact verify _ (by rw [neg_sq, Real.sq_sqrt (by norm_num)])
