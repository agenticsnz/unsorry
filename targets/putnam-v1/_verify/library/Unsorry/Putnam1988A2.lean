import Mathlib

open Set
abbrev putnam_1988_a2_solution : Prop := True

theorem putnam_1988_a2 (f : ℝ → ℝ)
    (hf : f = fun x ↦ Real.exp (x ^ 2)) :
    putnam_1988_a2_solution ↔
    (∃ a b : ℝ,
      a < b ∧
      ∃ g : ℝ → ℝ,
        (∃ x ∈ Ioo a b, g x ≠ 0) ∧
        DifferentiableOn ℝ g (Ioo a b) ∧
        ∀ x ∈ Ioo a b, deriv (fun y ↦ f y * g y) x = (deriv f x) * (deriv g x)) := by
  refine iff_of_true trivial ?_
  -- On (1,3) the logarithmic derivative 2x/(2x-1) has no pole.
  let g (x : ℝ) := Real.exp (x + Real.log (2*x-1) / 2)
  have hg (x : ℝ) (hx : x ∈ Ioo (1 : ℝ) 3) :
      HasDerivAt g (g x * (1 + (2 / (2*x-1)) / 2)) x := by
    have hne : 2*x-1 ≠ 0 := by linarith [hx.1]
    have h : HasDerivAt (fun t : ℝ => 2*t-1) 2 x := by
      simpa using (((hasDerivAt_id' x).const_mul (2 : ℝ)).sub_const 1)
    exact ((hasDerivAt_id' x).add ((h.log hne).div_const 2)).exp
  refine ⟨1, 3, by norm_num, g, ⟨2, by norm_num, (Real.exp_pos _).ne'⟩,
    fun x hx => (hg x hx).differentiableAt.differentiableWithinAt, ?_⟩
  intro x hx
  have hne : 2*x-1 ≠ 0 := by linarith [hx.1]
  have h : HasDerivAt f (f x * (2*x)) x := by
    rw [hf]
    simpa using ((hasDerivAt_id' x).pow 2).exp
  change deriv (f * g) x = _
  rw [(h.mul (hg x hx)).deriv, h.deriv, (hg x hx).deriv]
  field_simp
  ring
