import Mathlib.Analysis.SpecialFunctions.Trigonometric.ArctanDeriv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

theorem putnam_1968_a1 : 22/7 - Real.pi = ∫ x in (0)..1, x^4 * (1 - x)^4 / (1 + x^2) := by
  let F (x : ℝ) := x^7/7 - 2*x^6/3 + x^5 - 4*x^3/3 + 4*x - 4*Real.arctan x
  have hF (x : ℝ) : HasDerivAt F (x^4 * (1 - x)^4 / (1 + x^2)) x := by
    have h := hasDerivAt_id' x
    have h₁ := ((h.fun_pow 7).div_const 7).sub (((h.fun_pow 6).const_mul 2).div_const 3)
    have h₂ := (h₁.add (h.fun_pow 5)).sub (((h.fun_pow 3).const_mul 4).div_const 3)
    apply ((h₂.add (h.const_mul 4)).sub ((Real.hasDerivAt_arctan x).const_mul 4)).congr_deriv
    field_simp [show 1 + x^2 ≠ 0 by positivity]
    ring
  have hc : Continuous (fun x : ℝ => x^4 * (1 - x)^4 / (1 + x^2)) :=
    ((continuous_id.pow 4).mul ((continuous_const.sub continuous_id).pow 4)).div
      (continuous_const.add (continuous_id.pow 2)) (fun x => by dsimp; positivity)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hF x) (hc.intervalIntegrable 0 1)]
  norm_num [F, Real.arctan_one]
  ring
