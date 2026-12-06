import Mathlib

/-!
Goal `algebra-amgm-faxinrrp2msqrt2geq2mxm1div2x`:
For every `x > 0`, `x + 1 / (2 * x) ≥ √2` because
`x + 1 / (2 * x) - √2 = (2 * x - √2)^2 / (4 * x) ≥ 0`,
which rearranges to `2 - √2 ≥ 2 - x - 1 / (2 * x)`.
-/

theorem algebra_amgm_faxinrrp2msqrt2geq2mxm1div2x :
    ∀ x > 0, 2 - Real.sqrt 2 ≥ 2 - x - 1 / (2 * x) := by
  intro x hx
  have hsq : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have hdiff : x + 1 / (2 * x) - Real.sqrt 2 = (2 * x - Real.sqrt 2) ^ 2 / (4 * x) := by
    field_simp
    ring_nf
    linarith [hsq]
  have hnn : 0 ≤ (2 * x - Real.sqrt 2) ^ 2 / (4 * x) := by positivity
  linarith
