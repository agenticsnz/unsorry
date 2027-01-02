import Mathlib

abbrev putnam_1986_a1_solution : ℝ := 18

theorem putnam_1986_a1 (S : Set ℝ) (f : ℝ → ℝ)
    (hS : S = {x : ℝ | x ^ 4 + 36 ≤ 13 * x ^ 2})
    (hf : f = fun x ↦ x ^ 3 - 3 * x) :
    IsGreatest
    {f x | x ∈ S}
    putnam_1986_a1_solution := by
  subst S f
  unfold putnam_1986_a1_solution
  constructor
  · exact ⟨3, by norm_num, by norm_num⟩
  · rintro _ ⟨x, hx, rfl⟩
    change x ^ 4 + 36 ≤ 13 * x ^ 2 at hx
    have hs : x ^ 2 ≤ 9 := by nlinarith [sq_nonneg (x ^ 2 - 9)]
    have hb : 0 ≤ 3 - x := by nlinarith [sq_nonneg (x - 3)]
    have hq : 0 ≤ x ^ 2 + 3*x + 6 := by nlinarith [sq_nonneg (2*x + 3)]
    change x ^ 3 - 3*x ≤ 18
    nlinarith [mul_nonneg hb hq]
