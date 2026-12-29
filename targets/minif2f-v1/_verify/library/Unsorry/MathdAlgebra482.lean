import Mathlib

open BigOperators Real Nat Topology Rat

theorem mathd_algebra_482 (m n : ℕ) (k : ℝ) (f : ℝ → ℝ) (h₀ : Nat.Prime m) (h₁ : Nat.Prime n)
  (h₂ : ∀ x, f x = x ^ 2 - 12 * x + k) (h₃ : f m = 0) (h₄ : f n = 0) (h₅ : m ≠ n) : k = 35 := by
  rw [h₂] at h₃ h₄
  have hp : ((m : ℝ) - n) * ((m : ℝ) + n - 12) = 0 := by
    linarith only [h₃, h₄]
  have hne : (m : ℝ) ≠ n := by exact_mod_cast h₅
  have hsum : (m : ℝ) + n = 12 :=
    sub_eq_zero.mp ((mul_eq_zero.mp hp).resolve_left (sub_ne_zero.mpr hne))
  have hs : m + n = 12 := by exact_mod_cast hsum
  have choices : ∀ i : Fin 13, Nat.Prime i.val → Nat.Prime (12 - i.val) →
      i.val = 5 ∨ i.val = 7 := by decide
  have hm : m = 5 ∨ m = 7 := by
    apply choices ⟨m, by omega⟩ h₀
    change Nat.Prime (12 - m)
    rwa [show 12 - m = n by omega]
  rcases hm with rfl | rfl <;> norm_num at h₃ <;> linarith
