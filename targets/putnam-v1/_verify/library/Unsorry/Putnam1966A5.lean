import Mathlib.Topology.Algebra.Ring.Real

open Topology Filter

theorem putnam_1966_a5 (C : Set (ℝ → ℝ))
(hC : C = {f : ℝ → ℝ | Continuous f})
(T : (ℝ → ℝ) → (ℝ → ℝ))
(imageTC : ∀ f ∈ C, T f ∈ C)
(linearT : ∀ a b : ℝ, ∀ f ∈ C, ∀ g ∈ C,
  T ((fun _ => a)*f + (fun _ => b)*g) = (fun _ => a)*(T f) + (fun _ => b)*(T g))
(localT : ∀ r s : ℝ, r ≤ s → ∀ f ∈ C, ∀ g ∈ C,
  (∀ x ∈ Set.Icc r s, f x = g x) → (∀ x ∈ Set.Icc r s, T f x = T g x))
: ∃ f ∈ C, ∀ g ∈ C, T g = f * g := by
  have hconst (a : ℝ) : (fun _ : ℝ => a) ∈ C := by
    rw [hC]
    exact continuous_const
  have h₁ : (1 : ℝ → ℝ) ∈ C := hconst 1
  refine ⟨T 1, imageTC 1 h₁, ?_⟩
  intro g hg
  funext x
  have hlocal := localT x x le_rfl g hg _ (hconst (g x)) (by simp) x ⟨le_rfl, le_rfl⟩
  have hlin := linearT (g x) 0 1 h₁ 1 h₁
  change T ((fun _ => g x) * 1 + 0 * 1) = (fun _ => g x) * T 1 + 0 * T 1 at hlin
  simp only [mul_one, zero_mul, add_zero] at hlin
  rw [hlocal, hlin]
  exact mul_comm _ _
