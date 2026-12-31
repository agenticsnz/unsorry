import Mathlib

open  Real
noncomputable abbrev putnam_1986_a3_solution : ℝ := Real.pi / 2

theorem putnam_1986_a3 (cot : ℝ → ℝ)
(fcot : cot = fun θ ↦ cos θ / sin θ)
(arccot : ℝ → ℝ)
(harccot : ∀ t : ℝ, t ≥ 0 → arccot t ∈ Set.Ioc 0 (Real.pi / 2) ∧ cot (arccot t) = t)
: (∑' n : ℕ, arccot (n ^ 2 + n + 1) = putnam_1986_a3_solution) := by
  have inverse (t : ℝ) (ht : 0 < t) : arccot t = arctan (1 / t) := by
    obtain ⟨⟨h0, h1⟩, he⟩ := harccot t ht.le
    rw [fcot] at he
    have lt : arccot t < π / 2 := by
      refine lt_of_le_of_ne h1 ?_
      intro h
      rw [h] at he
      simp at he
      linarith
    have ratio : tan (arccot t) = 1 / t := by
      rw [Real.tan_eq_sin_div_cos, one_div]
      conv_rhs => rw [← he, inv_div]
    rw [← ratio, arctan_tan (by linarith [Real.pi_pos]) lt]
  let b (n : ℕ) := arctan n
  have step (n : ℕ) : arccot ((n : ℝ) ^ 2 + n + 1) = b (n + 1) - b n := by
    simp only [b, Nat.cast_add, Nat.cast_one]
    rw [inverse _ (by positivity), sub_eq_add_neg, ← Real.arctan_neg,
      Real.arctan_add (by nlinarith [show (0 : ℝ) ≤ n by positivity] :
        ((n : ℝ) + 1) * (-n : ℝ) < 1)]
    congr 1
    ring
  apply HasSum.tsum_eq
  apply (hasSum_iff_tendsto_nat_of_nonneg (fun n =>
    (harccot ((n : ℝ)^2 + n + 1) (by positivity)).1.1.le) _).mpr
  simp_rw [step, Finset.sum_range_sub]
  have hlim : Filter.Tendsto b Filter.atTop (nhds (π / 2)) :=
    (Real.tendsto_arctan_atTop.mono_right nhdsWithin_le_nhds).comp
      tendsto_natCast_atTop_atTop
  simpa [b, putnam_1986_a3_solution] using hlim
