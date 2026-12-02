import Mathlib.Analysis.Asymptotics.SpecificAsymptotics
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

open Filter Topology

theorem putnam_1970_a4 (x : ℕ → ℝ)
(hxlim : Tendsto (fun n => x (n+2) - x n) atTop (𝓝 0))
: Tendsto (fun n => (x (n+1) - x (n))/(n+1)) atTop (𝓝 0) := by
  let d (n : ℕ) := x (n+1) - x n
  let b : ℕ → ℝ
    | 0 => |d 0|
    | n+1 => |x (n+2) - x n|
  have hb : Tendsto b atTop (𝓝 0) := by
    apply (tendsto_add_atTop_iff_nat 1).mp
    simpa [b] using hxlim.abs
  have hbound (n : ℕ) : |d n| ≤ ∑ i ∈ Finset.range (n+1), b i := by
    induction n with
    | zero => simp [b]
    | succ n ih =>
      have hstep : d (n+1) = -d n + (x (n+2) - x n) := by
        dsimp [d]
        ring
      rw [hstep, Finset.sum_range_succ]
      exact (abs_add_le _ _).trans (by simpa [b] using add_le_add_right ih (b (n+1)))
  have hlim := hb.cesaro.comp (tendsto_add_atTop_nat 1)
  apply squeeze_zero_norm (a := fun n : ℕ => (∑ i ∈ Finset.range (n+1), b i) / (n+1))
  · intro n
    rw [Real.norm_eq_abs, abs_div, abs_of_nonneg (show (0 : ℝ) ≤ n + 1 by positivity)]
    exact div_le_div_of_nonneg_right (hbound n) (by positivity)
  · simpa [Function.comp_def, div_eq_inv_mul] using hlim
