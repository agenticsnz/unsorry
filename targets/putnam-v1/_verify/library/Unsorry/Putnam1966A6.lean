import Unsorry.Putnam1966A6S3
import Unsorry.Putnam1966A6S4
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Order.Basic
import Mathlib.Tactic.NormNum

set_option autoImplicit false
set_option relaxedAutoImplicit false

open Topology Filter

theorem putnam_1966_a6 (a : ℕ → (ℕ → ℝ))
    (ha : ∀ n ≥ 1, a n n = n ∧
      ∀ m ≥ 1, m < n → a n m = m * Real.sqrt (1 + a n (m + 1))) :
    Tendsto (fun n => a n 1) atTop (𝓝 3) := by
  have hdiv : Tendsto (fun n : ℕ => (6 : ℝ) / ((n : ℝ) + 2)) atTop (𝓝 0) := by
    have h : Tendsto (fun n : ℕ => (6 : ℝ) / ((n + 2 : ℕ) : ℝ)) atTop (𝓝 0) :=
      (tendsto_const_div_atTop_nhds_zero_nat (6 : ℝ)).comp (tendsto_add_atTop_nat 2)
    simpa only [Nat.cast_add, Nat.cast_ofNat] using h
  have hlo : Tendsto (fun n : ℕ => (3 : ℝ) - 6 / ((n : ℝ) + 2)) atTop (𝓝 3) := by
    simpa only [sub_zero] using
      (tendsto_const_nhds (x := (3 : ℝ)) (f := (atTop : Filter ℕ))).sub hdiv
  refine hlo.squeeze' tendsto_const_nhds ?_ ?_
  · filter_upwards [eventually_ge_atTop (1 : ℕ)] with n hn
    have h := putnam_1966_a6_lower a ha n 1 hn le_rfl hn
    norm_num at h ⊢
    exact h
  · filter_upwards [eventually_ge_atTop (1 : ℕ)] with n hn
    have h := putnam_1966_a6_upper a ha n 1 hn le_rfl hn
    norm_num at h ⊢
    exact h
