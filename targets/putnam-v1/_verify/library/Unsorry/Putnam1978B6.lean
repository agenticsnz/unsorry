import Mathlib

open Set Real Filter Topology Polynomial

theorem putnam_1978_b6 (a : ℕ → ℕ → ℝ)
(ha : ∀ i j, a i j ∈ Icc 0 1)
(m n : ℕ)
(mnpos : m > 0 ∧ n > 0)
: ((∑ i ∈ Finset.Icc 1 n, ∑ j ∈ Finset.Icc 1 (m * i), a i j / i) ^ 2 ≤ 2 * m * ∑ i ∈ Finset.Icc 1 n, ∑ j ∈ Finset.Icc 1 (m * i), a i j) := by
  let r (i : ℕ) := ∑ j ∈ Finset.Icc 1 (m * i), a i j
  let x (i : ℕ) := r i / i
  have hr (i : ℕ) : 0 ≤ r i := Finset.sum_nonneg fun j _ => (ha i j).1
  have hx (i : ℕ) : 0 ≤ x i := div_nonneg (hr i) (Nat.cast_nonneg i)
  have hm (i : ℕ) (hi : 1 ≤ i) : x i ≤ (m : ℝ) := by
    have hp : (0 : ℝ) < i := by exact_mod_cast hi
    apply (div_le_iff₀ hp).mpr
    have h := (Finset.Icc 1 (m * i)).sum_le_card_nsmul (a i) 1 (fun j _ => (ha i j).2)
    simpa [r, Nat.card_Icc] using h
  have bound (k : ℕ) : (∑ i ∈ Finset.Icc 1 k, x i) ≤ (k : ℝ) * m := by
    have h := (Finset.Icc 1 k).sum_le_card_nsmul x (m : ℝ)
      (fun i hi => hm i (Finset.mem_Icc.mp hi).1)
    simpa [Nat.card_Icc, nsmul_eq_mul] using h
  have step (k : ℕ) : (∑ i ∈ Finset.Icc 1 k, x i) ^ 2 ≤
      2 * (m : ℝ) * ∑ i ∈ Finset.Icc 1 k, r i := by
    induction k with
    | zero => simp
    | succ k ih =>
      have hp : 1 ≤ k + 1 := Nat.succ_pos _
      have hpos : (0 : ℝ) < ↑(k + 1 : ℕ) := by exact_mod_cast hp
      have he : x (k + 1) * ↑(k + 1 : ℕ) = r (k + 1) :=
        div_mul_cancel₀ _ hpos.ne'
      have hs := bound (k + 1)
      rw [Finset.sum_Icc_succ_top hp] at hs
      have hle : 2 * (∑ i ∈ Finset.Icc 1 k, x i) + x (k + 1) ≤
          2 * (↑(k + 1 : ℕ) : ℝ) * m := by
        linarith [hx (k + 1)]
      rw [Finset.sum_Icc_succ_top hp, Finset.sum_Icc_succ_top hp]
      nlinarith only [ih, mul_le_mul_of_nonneg_right hle (hx (k + 1)),
        congrArg (fun y : ℝ => 2 * m * y) he]
  simp_rw [← Finset.sum_div]
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero mnpos.2.ne'
  exact step (k + 1)
