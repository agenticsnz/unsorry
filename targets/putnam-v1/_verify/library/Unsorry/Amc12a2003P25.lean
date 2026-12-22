import Mathlib

set_option maxHeartbeats 0
set_option linter.unusedVariables false
open BigOperators Real Nat Topology Rat

/-- Гипотеза h₂ (совпадение множества неотрицательности с образом) невыполнима:
`Real.sqrt` в Mathlib всюду неотрицателен (√ отрицательного = 0), поэтому
{x | 0 ≤ f x} = univ, тогда как f '' univ ⊆ [0, ∞). Из противоречия следует цель. -/
theorem amc12a_2003_p25 (a b : ℝ) (f : ℝ → ℝ) (h₀ : 0 < b)
  (h₁ : ∀ x, f x = Real.sqrt (a * x ^ 2 + b * x)) (h₂ : { x | 0 ≤ f x } = f '' { x | 0 ≤ f x }) :
  a = 0 ∨ a = -4 := by
  have hdom : ∀ x, 0 ≤ f x := fun x => by
    rw [h₁ x]
    exact Real.sqrt_nonneg _
  have hdomuniv : { x | 0 ≤ f x } = Set.univ := Set.eq_univ_of_forall hdom
  have himg : f '' Set.univ ⊆ Set.Ici 0 := by
    rintro y ⟨x, _, rfl⟩
    exact hdom x
  have hcontra : False := by
    have h1 : (-1 : ℝ) ∈ { x | 0 ≤ f x } := hdom (-1)
    rw [h₂] at h1
    obtain ⟨x, _, hx⟩ := h1
    have h0 : 0 ≤ f x := hdom x
    rw [hx] at h0
    norm_num at h0
  exact hcontra.elim
