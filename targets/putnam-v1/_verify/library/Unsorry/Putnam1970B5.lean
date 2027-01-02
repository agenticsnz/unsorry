import Mathlib

open Metric Set EuclideanGeometry Filter Topology

theorem putnam_1970_b5 (ramp : ℤ → (ℝ → ℝ))
(ramp_def : ramp = fun (n : ℤ) => (fun (x : ℝ) => if x ≤ -n then (-n : ℝ) else (if -n < x ∧ x ≤ n then x else (n : ℝ))))
(F : ℝ → ℝ)
: Continuous F ↔ (∀ n : ℕ, Continuous ((ramp n) ∘ F)) := by
  have hr (n : ℕ) (y : ℝ) :
      ramp n y = max (-(n : ℝ)) (min y (n : ℝ)) := by
    rw [ramp_def]
    push_cast
    have hn : -(n : ℝ) ≤ n := by linarith [show (0 : ℝ) ≤ n by positivity]
    by_cases h : y ≤ -(n : ℝ)
    · rw [if_pos h, min_eq_left (h.trans hn), max_eq_left h]
    rw [if_neg h]
    by_cases h' : y ≤ (n : ℝ)
    · rw [if_pos ⟨lt_of_not_ge h,h'⟩,min_eq_left h',max_eq_right (le_of_not_ge h)]
    rw [if_neg (fun e => h' e.2),min_eq_right (le_of_not_ge h'),max_eq_right hn]
  constructor
  · intro h n
    have hrn : Continuous (ramp n) := by
      rw [show ramp n = (fun y => max (-(n : ℝ)) (min y (n : ℝ))) from funext (hr n)]
      fun_prop
    exact hrn.comp h
  · intro h
    rw [continuous_iff_continuousAt]
    intro x
    obtain ⟨n,hn⟩ := exists_nat_gt |F x|
    obtain ⟨ha,hb⟩ := abs_lt.mp hn
    have ht : ContinuousAt ((ramp n) ∘ F) x := (h n).continuousAt
    have hx : ((ramp n) ∘ F) x = F x := by
      rw [Function.comp_apply, hr, min_eq_left hb.le, max_eq_right ha.le]
    have hu : Ioo (-(n : ℝ)) (n : ℝ) ∈ 𝓝 (((ramp n) ∘ F) x) := by
      rw [hx]
      exact Ioo_mem_nhds ha hb
    apply ht.congr_of_eventuallyEq
    filter_upwards [ht.preimage_mem_nhds hu] with y hy
    change (ramp n (F y)) ∈ Ioo (-(n : ℝ)) (n : ℝ) at hy
    rw [Function.comp_apply, hr]
    rw [hr, Set.mem_Ioo] at hy
    have hlo : -(n : ℝ) < min (F y) (n : ℝ) :=
      (lt_max_iff.mp hy.1).resolve_left (lt_irrefl _)
    rw [max_eq_right hlo.le] at hy ⊢
    have hhi : F y < (n : ℝ) :=
      (min_lt_iff.mp hy.2).resolve_right (lt_irrefl _)
    exact (min_eq_left hhi.le).symm
