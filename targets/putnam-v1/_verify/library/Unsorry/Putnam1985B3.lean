import Mathlib

open Set Filter Topology Real Polynomial Function

theorem putnam_1985_b3 (a : ℕ → ℕ → ℕ)
(apos : ∀ m n : ℕ, a m n > 0)
(ha : ∀ k : ℕ, k > 0 → {(m, n) : ℕ × ℕ | m > 0 ∧ n > 0 ∧ a m n = k}.encard = 8)
: (∃ m n, m > 0 ∧ n > 0 ∧ a m n > m * n) := by
  by_contra! h
  let fiber (k : ℕ) := {(m, n) : ℕ × ℕ | m > 0 ∧ n > 0 ∧ a m n = k}
  let R := Finset.Icc 1 (2 ^ 17 : ℕ)
  have upper : (⋃ i ∈ R, fiber i).encard ≤ (↑(2 ^ 17 : ℕ) : ℕ∞) * 8 := by
    calc
      _ ≤ ∑ i ∈ R, (fiber i).encard := R.set_encard_biUnion_le fiber
      _ = ∑ _i ∈ R, (8 : ℕ∞) := by
        apply Finset.sum_congr rfl
        intro i hi
        exact ha i (Finset.mem_Icc.mp hi).1
      _ = _ := by
        rw [Finset.sum_const, nsmul_eq_mul]
        simp only [R, Nat.card_Icc, Nat.add_sub_cancel]
  -- In the strip 2^i ≤ m < 2^(i+1), encode 2^16 points by quotient and remainder.
  let index := Fin 17 × Fin (2 ^ 16)
  let pair (v : index) : ℕ × ℕ :=
    (2 ^ v.1.val + v.2.val % 2 ^ v.1.val, v.2.val / 2 ^ v.1.val + 1)
  have strip (v : index) : 2 ^ v.1.val ≤ (pair v).1 ∧ (pair v).1 < 2 ^ (v.1.val + 1) := by
    dsimp [pair]
    rw [pow_succ]
    have := Nat.mod_lt v.2.val (show 0 < 2 ^ v.1.val by positivity)
    omega
  have inj : Injective pair := by
    have ord (u v : index) (e : pair u = pair v) : v.1.val ≤ u.1.val := by
      by_contra! hlt
      have hle := Nat.pow_le_pow_right (by decide : 0 < 2) hlt
      have hl := (strip v).1
      rw [← e] at hl
      exact ((strip u).2.not_ge (hle.trans hl))
    rintro ⟨i, j⟩ ⟨k, l⟩ he
    have e : i = k := Fin.ext (le_antisymm (ord _ _ he.symm) (ord _ _ he))
    subst k
    obtain ⟨hm, hn⟩ := Prod.mk.inj he
    have hm' := Nat.add_left_cancel hm
    have hn' := Nat.add_right_cancel hn
    have decomp := Nat.mod_add_div j.val (2 ^ i.val)
    rw [hm', hn', Nat.mod_add_div] at decomp
    exact Prod.ext rfl (Fin.ext decomp.symm)
  have into : MapsTo pair Set.univ (⋃ i ∈ R, fiber i) := by
    intro v _
    let d := 2 ^ v.1.val
    have hd : 0 < d := by unfold d; positivity
    have hm : 0 < (pair v).1 := hd.trans_le (strip v).1
    have hn : 0 < (pair v).2 := Nat.succ_pos _
    have hn' : (pair v).2 ≤ 2 ^ (16 - v.1.val) := by
      apply (Nat.div_lt_iff_lt_mul hd).mpr
      unfold d
      rw [← pow_add, Nat.sub_add_cancel (by have := v.1.isLt; omega)]
      exact v.2.isLt
    have hprod : (pair v).1 * (pair v).2 ≤ 2 ^ 17 := by
      apply (Nat.mul_le_mul (strip v).2.le hn').trans
      rw [← pow_add, show v.1.val + 1 + (16 - v.1.val) = 17 by have := v.1.isLt; omega]
    apply Set.mem_iUnion₂.mpr
    exact ⟨a (pair v).1 (pair v).2, Finset.mem_Icc.mpr
      ⟨apos _ _, (h _ _ hm hn).trans hprod⟩, hm, hn, rfl⟩
  have bad := (Set.encard_le_encard_of_injOn into inj.injOn).trans upper
  rw [Set.encard_eq_coe_toFinset_card, Set.toFinset_univ, Finset.card_univ] at bad
  simp only [index, Fintype.card_prod, Fintype.card_fin] at bad
  norm_num at bad
