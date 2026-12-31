import Mathlib

open Topology Filter Polynomial Set

theorem putnam_2001_b1 (n : ℕ)
  (hn : n > 0) (hn' : Even n)
  (nums : Fin n → Fin n → ℤ)
  (colors : Fin n → Fin n → Fin 2)
  (hnums : ∀ k l, nums k l = k * n + l + 1)
  (hcolorsrows : ∀ k, (∑ l, (if (colors k l = 0) then 1 else 0)) = n / 2)
  (hcolorscols : ∀ l, (∑ k, (if (colors k l = 0) then 1 else 0)) = n / 2) :
  (∑ k, ∑ l, (if (colors k l = 0) then (nums k l) else 0)) = (∑ k, ∑ l, (if (colors k l = 1) then (nums k l) else 0)) := by
  let w (k l : Fin n) : ℤ := if colors k l = 0 then 1 else -1
  have balanced (c : Fin n → Fin 2)
      (hc : (∑ i, if c i = 0 then 1 else 0) = n / 2) :
      (∑ i, if c i = 0 then (1 : ℤ) else -1) = 0 := by
    have h (i : Fin n) : (if c i = 0 then (1 : ℤ) else -1) =
        2 * ((↑(if c i = 0 then 1 else 0 : ℕ)) : ℤ) - 1 := by
      split <;> norm_num
    simp_rw [h]
    rw [Finset.sum_sub_distrib, ← Finset.mul_sum, ← Nat.cast_sum, hc,
      Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, mul_one]
    obtain ⟨m, hm⟩ := hn'
    obtain ⟨j, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (show m ≠ 0 by omega)
    omega
  have row (k) : ∑ l, w k l = 0 := balanced (colors k) (hcolorsrows k)
  have col (l) : ∑ k, w k l = 0 := balanced (fun k => colors k l) (hcolorscols l)
  have term (k l) : (if colors k l = 0 then nums k l else 0) -
      (if colors k l = 1 then nums k l else 0) =
      (k.val : ℤ) * n * w k l + ((l.val : ℤ) + 1) * w k l := by
    rw [hnums]
    have h : colors k l = 0 ∨ colors k l = 1 := by
      have := (colors k l).isLt
      omega
    rcases h with h | h <;> simp [w, h] <;> ring
  apply sub_eq_zero.mp
  rw [← Finset.sum_sub_distrib]
  simp_rw [← Finset.sum_sub_distrib, term, Finset.sum_add_distrib]
  rw [Finset.sum_comm (f := fun k l => ((l.val : ℤ) + 1) * w k l)]
  simp only [← Finset.mul_sum, row, col, mul_zero, Finset.sum_const_zero, add_zero]
