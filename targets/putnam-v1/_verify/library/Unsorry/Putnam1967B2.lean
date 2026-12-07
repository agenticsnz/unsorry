import Mathlib

open Nat Topology Filter

theorem putnam_1967_b2 (p r A B C α β γ : ℝ)
    (prbound : 0 ≤ p ∧ p ≤ 1 ∧ 0 ≤ r ∧ r ≤ 1)
    (id1 : ∀ x y : ℝ, (p * x + (1 - p) * y) ^ 2 = A * x ^ 2 + B * x * y + C * y ^ 2)
    (id2 : ∀ x y : ℝ, (p * x + (1 - p) * y) * (r * x + (1 - r) * y) =
      α * x ^ 2 + β * x * y + γ * y ^ 2) :
    max (max A B) C ≥ 4 / 9 ∧ max (max α β) γ ≥ 4 / 9 := by
  have hA : A = p ^ 2 := by have := id1 1 0; linarith
  have hC : C = (1 - p) ^ 2 := by have := id1 0 1; linarith
  have hB : B = 2 * p * (1 - p) := by have := id1 1 1; linarith
  have hα : α = p * r := by have := id2 1 0; linarith
  have hγ : γ = (1 - p) * (1 - r) := by have := id2 0 1; linarith
  have hβ : β = p * (1 - r) + (1 - p) * r := by have := id2 1 1; linarith
  rcases prbound with ⟨hp0, hp1, hr0, hr1⟩
  constructor
  · by_contra hlt
    push_neg at hlt
    have h1 : A < 4 / 9 := lt_of_le_of_lt (le_trans (le_max_left A B) (le_max_left _ C)) hlt
    have h2 : B < 4 / 9 := lt_of_le_of_lt (le_trans (le_max_right A B) (le_max_left _ C)) hlt
    have h3 : C < 4 / 9 := lt_of_le_of_lt (le_max_right _ C) hlt
    nlinarith [sq_nonneg (p - 2 / 3), sq_nonneg (p - 1 / 3)]
  · by_contra hlt
    push_neg at hlt
    have h1 : α < 4 / 9 := lt_of_le_of_lt (le_trans (le_max_left α β) (le_max_left _ γ)) hlt
    have h2 : β < 4 / 9 := lt_of_le_of_lt (le_trans (le_max_right α β) (le_max_left _ γ)) hlt
    have h3 : γ < 4 / 9 := lt_of_le_of_lt (le_max_right _ γ) hlt
    have hsum : α + β + γ = 1 := by rw [hα, hβ, hγ]; ring
    have hdisc : 4 * α * γ ≤ β ^ 2 := by
      have : β ^ 2 - 4 * α * γ = (p - r) ^ 2 := by rw [hα, hβ, hγ]; ring
      nlinarith [sq_nonneg (p - r)]
    have hprod : 0 < (4 / 9 - α) * (4 / 9 - γ) := mul_pos (by linarith) (by linarith)
    nlinarith
