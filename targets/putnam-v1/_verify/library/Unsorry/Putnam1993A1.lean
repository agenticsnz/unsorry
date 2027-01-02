import Mathlib

noncomputable abbrev putnam_1993_a1_solution : ℝ := 4 / 9

theorem putnam_1993_a1 : 0 < putnam_1993_a1_solution ∧ putnam_1993_a1_solution < (4 * Real.sqrt 2) / 9 ∧ (∫ x in Set.Ioo 0 ((Real.sqrt 2) / 3), max (putnam_1993_a1_solution - (2 * x - 3 * x ^ 3)) 0) = (∫ x in Set.Ioo 0 ((Real.sqrt 6) / 3), max ((2 * x - 3 * x ^ 3) - putnam_1993_a1_solution) 0) := by
  unfold putnam_1993_a1_solution
  have h2 := Real.sq_sqrt (show (0:ℝ) ≤ 2 by norm_num)
  have h6 := Real.sq_sqrt (show (0:ℝ) ≤ 6 by norm_num)
  have s2 := Real.sqrt_nonneg 2
  have s6 := Real.sqrt_nonneg 6
  refine ⟨by norm_num,by nlinarith,?_⟩
  let a := Real.sqrt 2 / 3
  let b := Real.sqrt 6 / 3
  let t : ℝ := 2 / 3
  have ha : 0 ≤ a := by unfold a; positivity
  have hat : a ≤ t := by unfold a t; nlinarith
  have htb : t ≤ b := by unfold t b; nlinarith
  let F (x : ℝ) := 4 / 9 - (2*x-3*x^3)
  let P (x : ℝ) := max (F x) 0
  let Q (x : ℝ) := max ((2*x-3*x^3)-4/9) 0
  have cp : Continuous P := by unfold P F; fun_prop
  have cq : Continuous Q := by unfold Q; fun_prop
  have factor (x : ℝ) : F x = (3*x-2)*(9*x^2+6*x-2)/9 := by unfold F; ring
  have pos (x : ℝ) (hx : a ≤ x) : 0 ≤ 9*x^2+6*x-2 := by
    unfold a at hx
    nlinarith
  have pzero : (∫ x in a..t, P x) = 0 := by
    have eq : Set.EqOn P (fun _ => (0:ℝ)) (Set.uIcc a t) := by
      intro x hx
      rw [Set.uIcc_of_le hat] at hx
      refine max_eq_right ?_
      rw [factor]
      have h : x ≤ 2/3 := hx.2
      exact div_nonpos_of_nonpos_of_nonneg
        (mul_nonpos_of_nonpos_of_nonneg (by linarith) (pos _ hx.1)) (by norm_num)
    rw [intervalIntegral.integral_congr eq]
    simp
  have qzero : (∫ x in t..b, Q x) = 0 := by
    have eq : Set.EqOn Q (fun _ => (0:ℝ)) (Set.uIcc t b) := by
      intro x hx
      rw [Set.uIcc_of_le htb] at hx
      refine max_eq_right (sub_nonpos.mpr ?_)
      have h : 2/3 ≤ x := hx.1
      have hf : 0 ≤ F x := by
        rw [factor]
        exact div_nonneg (mul_nonneg (by linarith) (pos _ (hat.trans hx.1))) (by norm_num)
      exact sub_nonneg.mp hf
    rw [intervalIntegral.integral_congr eq]
    simp
  have diff (x : ℝ) : P x - Q x = F x := by unfold P Q F; grind
  let H (x : ℝ) := 4/9*x - x^2 + 3/4*x^4
  have dh (x : ℝ) : HasDerivAt H (F x) x := by
    have id := hasDerivAt_id' x
    convert ((id.const_mul (4/9)).sub (id.pow 2)).add
      ((id.pow 4).const_mul (3/4)) using 1
    unfold F
    push_cast
    ring
  have fe : (∫ x in (0:ℝ)..t, P x) = (∫ x in (0:ℝ)..t, Q x) := by
    apply sub_eq_zero.mp
    rw [← intervalIntegral.integral_sub (cp.intervalIntegrable _ _) (cq.intervalIntegrable _ _)]
    simp_rw [diff]
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => dh x)
      ((show Continuous F by unfold F; fun_prop).intervalIntegrable _ _)]
    norm_num [H,t]
  change (∫ x in Set.Ioo (0:ℝ) a, P x) = (∫ x in Set.Ioo (0:ℝ) b, Q x)
  rw [← MeasureTheory.integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le ha,
    ← MeasureTheory.integral_Ioc_eq_integral_Ioo,
    ← intervalIntegral.integral_of_le ((ha.trans hat).trans htb)]
  have hleft := intervalIntegral.integral_add_adjacent_intervals (μ := MeasureTheory.volume)
    (cp.intervalIntegrable 0 a) (cp.intervalIntegrable a t)
  have hright := intervalIntegral.integral_add_adjacent_intervals (μ := MeasureTheory.volume)
    (cq.intervalIntegrable 0 t) (cq.intervalIntegrable t b)
  linarith
