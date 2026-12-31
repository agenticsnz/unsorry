import Mathlib

open MvPolynomial Real Nat
abbrev putnam_1987_b1_solution : ℝ := 1

theorem putnam_1987_b1 : (∫ x in (2)..4, sqrt (log (9 - x)) / (sqrt (log (9 - x)) + sqrt (log (x + 3))) = putnam_1987_b1_solution) := by
  let f (x : ℝ) := Real.sqrt (log (9-x)) / (Real.sqrt (log (9-x)) + Real.sqrt (log (x+3)))
  have hn (x : ℝ) (hx : x ∈ Set.Icc (2 : ℝ) 4) :
      Real.sqrt (log (9-x)) + Real.sqrt (log (x+3)) ≠ 0 := by
    exact (add_pos_of_pos_of_nonneg
      (Real.sqrt_pos.2 (log_pos (by linarith [hx.2]))) (Real.sqrt_nonneg _)).ne'
  have hi : IntervalIntegrable f MeasureTheory.volume 2 4 := by
    apply ContinuousOn.intervalIntegrable_of_Icc (by norm_num)
    intro x hx
    have ha : ContinuousAt (fun t : ℝ => Real.sqrt (log (9-t))) x :=
      ((continuousAt_const.sub continuousAt_id).log
        (show (9 : ℝ) - x ≠ 0 by linarith [hx.2])).sqrt
    have hb : ContinuousAt (fun t : ℝ => Real.sqrt (log (t+3))) x :=
      ((continuousAt_id.add continuousAt_const).log
        (show x + 3 ≠ 0 by linarith [hx.1])).sqrt
    exact (ha.div (ha.add hb) (hn x hx)).continuousWithinAt
  have hj : IntervalIntegrable (fun x => f (6-x)) MeasureTheory.volume 2 4 := by
    convert (hi.comp_sub_left 6).symm using 1 <;> norm_num
  have h : (∫ x in (2 : ℝ)..4, f x + f (6-x)) = ∫ _ in (2 : ℝ)..4, (1 : ℝ) := by
    apply intervalIntegral.integral_congr
    intro x hx
    rw [Set.uIcc_of_le (by norm_num : (2 : ℝ) ≤ 4)] at hx
    change f x + f (6-x) = 1
    unfold f
    rw [show 9 - (6-x) = x+3 by ring, show 6-x+3 = 9-x by ring,
      add_comm (Real.sqrt (log (x+3))), ← add_div, div_self (hn x hx)]
  rw [intervalIntegral.integral_add hi hj, intervalIntegral.integral_comp_sub_left f 6,
    show (6:ℝ)-4 = 2 by norm_num, show (6:ℝ)-2 = 4 by norm_num,
    intervalIntegral.integral_const, smul_eq_mul] at h
  change (∫ x in (2 : ℝ)..4, f x) = 1
  linarith
