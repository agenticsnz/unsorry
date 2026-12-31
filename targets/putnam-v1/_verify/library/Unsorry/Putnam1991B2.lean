import Mathlib

open Filter Topology

theorem putnam_1991_b2 (f g : ℝ → ℝ)
  (fgnconst : ¬∃ c, f = Function.const ℝ c ∨ g = Function.const ℝ c)
  (fgdiff : Differentiable ℝ f ∧ Differentiable ℝ g)
  (fadd : ∀ x y, f (x + y) = f x * f y - g x * g y)
  (gadd : ∀ x y, g (x + y) = f x * g y + g x * f y) :
  (deriv f 0 = 0) → (∀ x, (f x) ^ 2 + (g x) ^ 2 = 1) := by
  intro hd
  have h₀ := fadd 0 0
  have h₁ := gadd 0 0
  rw [zero_add] at h₀ h₁
  have gz : g 0 = 0 := by
    have hprod : (2 * f 0 - 1) * g 0 = 0 := by linarith
    rcases mul_eq_zero.mp hprod with h | h
    · exfalso
      nlinarith [sq_nonneg (g 0)]
    · exact h
  have fz : f 0 = 1 := by
    by_contra h
    apply fgnconst
    refine ⟨0, Or.inl ?_⟩
    funext x
    have ht := fadd x 0
    rw [add_zero, gz] at ht
    have he : f x * (f 0 - 1) = 0 := by linarith
    exact (mul_eq_zero.mp he).resolve_right (sub_ne_zero.mpr h)
  let R := fun t => f t ^ 2 + g t ^ 2
  have dR : Differentiable ℝ R := (fgdiff.1.pow 2).add (fgdiff.2.pow 2)
  have d0 : deriv R 0 = 0 := by
    have h := ((fgdiff.1 0).hasDerivAt.pow 2).add ((fgdiff.2 0).hasDerivAt.pow 2)
    change deriv (f ^ 2 + g ^ 2) 0 = _
    rw [h.deriv, hd, gz]
    norm_num
  have d (t : ℝ) : deriv R t = 0 := by
    have he : (fun s => R (t + s)) = fun s => R t * R s := by
      funext s
      unfold R
      rw [fadd, gadd]
      ring
    have h := congrArg (fun F : ℝ → ℝ => deriv F 0) he
    change deriv (fun s => R (t + s)) 0 = deriv (fun s => R t * R s) 0 at h
    rw [deriv_comp_const_add, add_zero, deriv_const_mul _ (dR 0), d0, mul_zero] at h
    exact h
  intro x
  change R x = 1
  rw [is_const_of_deriv_eq_zero dR d x 0]
  simp [R, fz, gz]
