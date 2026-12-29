import Mathlib

section

private lemma logBounds {x : ℝ} (hx : 1 < x) :
    -(1 / (x - 1)) < Real.log (1 - 1 / x) ∧
      Real.log (1 - 1 / x) < -(2 / (2 * x - 1)) := by
  have h : 0 < x - 1 := by linarith
  have hx' : 0 < x := by linarith
  have h' : 0 < 2 * x - 1 := by linarith
  have hy : 0 < 1 / (x - 1) := by positivity
  have h₁ := Real.lt_log_one_add_of_pos hy
  have h₂ := Real.log_lt_sub_one_of_pos (show 0 < 1 + 1 / (x - 1) by positivity)
    (by linarith)
  have hr : (1 - 1 / x) = (1 + 1 / (x - 1))⁻¹ := by
    field_simp
    ring
  have ht : 2 * (1 / (x - 1)) / (1 / (x - 1) + 2) = 2 / (2 * x - 1) := by
    field_simp
    ring
  rw [hr, Real.log_inv]
  rw [ht] at h₁
  constructor <;> linarith

end

open Nat Set Topology Filter

theorem putnam_2002_b3 (e : ℝ)
(he : e = Real.exp 1)
(f : ℤ → ℝ)
(hf : f = fun n : ℤ => 1/e - (1 - 1/n)^n)
: ∀ n : ℤ, n > 1 → 1/(2*n*e) < f n ∧ f n < 1/(n*e) := by
  intro n hn
  let x := (n : ℝ)
  have hx : 1 < x := by unfold x; exact_mod_cast hn
  have hx' : 0 < x := by linarith
  have hx₂ : 1 < 2 * x := by linarith
  have he' : 0 < e := he.symm ▸ Real.exp_pos 1
  have hle : Real.log e = 1 := by rw [he, Real.log_exp]
  let t := 1 - 1 / x
  let u := 1 - 1 / (2 * x)
  have ht : 0 < t := sub_pos.mpr ((div_lt_one hx').mpr hx)
  have hu : 0 < u := sub_pos.mpr ((div_lt_one (by positivity : 0 < 2 * x)).mpr hx₂)
  have ha : t / e < t ^ n := by
    apply (Real.log_lt_log_iff (div_pos ht he') (zpow_pos ht n)).mp
    rw [Real.log_div ht.ne' he'.ne', hle, Real.log_zpow]
    have hb := mul_lt_mul_of_pos_left (logBounds hx).1 (sub_pos.mpr hx)
    rw [mul_neg, mul_div_cancel₀ _ (sub_pos.mpr hx).ne'] at hb
    change Real.log t - 1 < x * Real.log t
    unfold t
    linarith
  have hb : t ^ n < u / e := by
    apply (Real.log_lt_log_iff (zpow_pos ht n) (div_pos hu he')).mp
    rw [Real.log_div hu.ne' he'.ne', hle, Real.log_zpow]
    have hc := mul_lt_mul_of_pos_left (logBounds hx).2 hx'
    have heq : x * -(2 / (2 * x - 1)) = -(1 / (2 * x - 1)) - 1 := by
      have h : x * 2 / (2 * x - 1) = 1 / (2 * x - 1) + 1 := by
        rw [div_eq_iff (sub_pos.mpr hx₂).ne', add_mul, div_mul_cancel₀ _ (sub_pos.mpr hx₂).ne']
        ring
      rw [mul_neg, ← mul_div_assoc, h]
      ring
    rw [heq] at hc
    refine hc.trans ?_
    unfold u
    linarith [(logBounds hx₂).1]
  rw [hf]
  change 1 / (2 * x * e) < 1 / e - t ^ n ∧ 1 / e - t ^ n < 1 / (x * e)
  have ea : t / e = 1 / e - 1 / (x * e) := by unfold t; rw [sub_div, div_div]
  have eb : u / e = 1 / e - 1 / (2 * x * e) := by unfold u; rw [sub_div, div_div]
  rw [ea] at ha
  rw [eb] at hb
  constructor <;> linarith
