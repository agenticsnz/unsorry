import Mathlib

open RingHom Set Nat Filter Topology

theorem putnam_1977_b5 (n : ℕ)
(hn : n > 1)
(a : Fin n → ℝ)
(A : ℝ)
(hA : A + ∑ i : Fin n, (a i)^2 < (1/((n : ℝ) - 1))*(∑ i : Fin n, a i)^2)
: ∀ i j : Fin n, i < j → A < 2*(a i)*(a j) := by
  intro i j hij
  let s := Finset.univ.erase i
  let b (k : Fin n) := a k + if k = j then a i else 0
  have hj : j ∈ s := Finset.mem_erase.mpr ⟨hij.ne', Finset.mem_univ j⟩
  have hs : (∑ k ∈ s, b k) = ∑ k, a k := by
    dsimp only [b]
    rw [Finset.sum_add_distrib, Finset.sum_ite_eq', if_pos hj]
    exact Finset.sum_erase_add _ _ (Finset.mem_univ i)
  have hs₂ : (∑ k ∈ s, b k ^ 2) = (∑ k, a k ^ 2) + 2 * a i * a j := by
    have he (k : Fin n) : b k ^ 2 =
        a k ^ 2 + if k = j then a i ^ 2 + 2 * a i * a j else 0 := by
      by_cases hk : k = j
      · subst k
        simp only [b, if_true]
        ring
      · simp [b, hk]
    simp_rw [he]
    rw [Finset.sum_add_distrib, Finset.sum_ite_eq', if_pos hj, ← add_assoc]
    exact congrArg (· + 2 * a i * a j)
      (Finset.sum_erase_add _ (fun k => a k ^ 2) (Finset.mem_univ i))
  have hc : (s.card : ℝ) = n - (1 : ℝ) := by
    rw [show s.card = n - 1 by simp [s], Nat.cast_sub (by omega : 1 ≤ n), Nat.cast_one]
  have h := sq_sum_le_card_mul_sum_sq (s := s) (f := b)
  rw [hs, hs₂, hc] at h
  have hp : (0 : ℝ) < n - (1 : ℝ) := sub_pos.mpr (by exact_mod_cast hn)
  rw [one_div, inv_mul_eq_div] at hA
  have hh : (∑ k, a k) ^ 2 / (n - (1 : ℝ)) ≤ (∑ k, a k ^ 2) + 2 * a i * a j := by
    apply (div_le_iff₀ hp).mpr
    rw [mul_comm]
    exact h
  linarith
