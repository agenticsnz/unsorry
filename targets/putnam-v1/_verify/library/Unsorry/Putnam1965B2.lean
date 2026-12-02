import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-- Summing the win indicators by rows or by columns counts the same matches. -/
theorem putnam_1965_b2 (n : ℕ) (_hn : n > 1) (won : Fin n → Fin n → Bool)
    (hirrefl : ∀ i : Fin n, won i i = false)
    (hantisymm : ∀ i j : Fin n, i ≠ j → won i j = ¬won j i)
    (w l : Fin n → ℤ)
    (hw : w = fun r : Fin n => ∑ j : Fin n, (if won r j then 1 else 0))
    (hl : l = fun r : Fin n => n - 1 - w r) :
    ∑ r : Fin n, (w r)^2 = ∑ r : Fin n, (l r)^2 := by
  let score (i j : Fin n) : ℤ := if won i j then 1 else 0
  have pair (i j : Fin n) : score i j + score j i = 1 - (if j = i then 1 else 0) := by
    by_cases heq : j = i
    · subst j
      simp [score, hirrefl]
    · have hij := hantisymm i j (Ne.symm heq)
      cases h₁ : won i j <;> cases h₂ : won j i <;> simp_all [score]
  have rows (i : Fin n) : (∑ j, score i j) + (∑ j, score j i) = (n : ℤ) - 1 := by
    rw [← Finset.sum_add_distrib]
    simp_rw [pair, Finset.sum_sub_distrib]
    simp
  have transpose : (∑ i, ∑ j, score j i) = ∑ i, w i := by
    rw [Finset.sum_comm, hw]
  have total : (∑ i, w i) + (∑ i, w i) = (n : ℤ) * (n - 1) := by
    calc
      _ = ∑ i, ((∑ j, score i j) + ∑ j, score j i) := by
        rw [Finset.sum_add_distrib, transpose, hw]
      _ = _ := by simp only [rows, Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have diff (i : Fin n) :
      (w i)^2 - (l i)^2 = ((n : ℤ) - 1) * (w i + w i - (n - 1)) := by
    rw [hl]
    dsimp
    ring
  apply sub_eq_zero.mp
  rw [← Finset.sum_sub_distrib]
  simp_rw [diff, ← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_add_distrib, total]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  ring
