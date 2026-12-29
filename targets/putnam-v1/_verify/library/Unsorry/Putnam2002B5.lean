import Mathlib

section

open Set

private lemma manyPalindromicBases (k : ℕ) :
    ∃ n : ℕ, {b : ℕ | b ≥ 1 ∧ (Nat.digits b n).length = 3 ∧
      List.Palindrome (Nat.digits b n)}.ncard ≥ k := by
  let m := 2 * k ^ 2 + 2
  let N := m * k.factorial
  let b (i : ℕ) := m * (k.factorial / (i + 1)) - 1
  let I : Set ℕ := ↑(Finset.range k)
  have hbase (i : ℕ) (hi : i ∈ I) : 2 * (i + 1) ^ 2 < b i ∧ (b i + 1) * (i + 1) = N := by
    have hik : i + 1 ≤ k := Finset.mem_range.mp hi
    have hd := Nat.div_mul_cancel (Nat.dvd_factorial (Nat.succ_pos i) hik)
    have hq : 0 < k.factorial / (i + 1) := by
      by_contra! h
      rw [Nat.eq_zero_of_le_zero h, zero_mul] at hd
      exact (Nat.factorial_pos k).ne hd
    have hm := Nat.le_mul_of_pos_right m hq
    have hi2 := Nat.pow_le_pow_left hik 2
    have hpos : 1 ≤ m * (k.factorial / (i + 1)) := by unfold m at *; omega
    constructor
    · unfold b m
      unfold m at hm
      omega
    · unfold b N
      rw [Nat.sub_add_cancel hpos, mul_assoc, hd]
  let S := {a : ℕ | a ≥ 1 ∧ (Nat.digits a (N ^ 2)).length = 3 ∧
    List.Palindrome (Nat.digits a (N ^ 2))}
  have hf : S.Finite := by
    apply (Set.finite_Iic (N ^ 2)).subset
    intro a ha
    have hl := ha.2.1
    by_contra! hh
    have hlt : N ^ 2 < a := lt_of_not_ge hh
    have hn : N ^ 2 ≠ 0 := by
      have := Nat.factorial_pos k
      unfold N m
      positivity
    rw [Nat.digits_of_lt _ _ hn hlt] at hl
    cases hl
  have hinj : Set.InjOn b I := by
    intro i hi j hj hij
    have e := (hbase i hi).2.trans (hbase j hj).2.symm
    rw [hij] at e
    exact Nat.succ.inj (Nat.mul_left_cancel (Nat.succ_pos _) e)
  refine ⟨N ^ 2, ?_⟩
  change k ≤ S.ncard
  calc
    k = (b '' I).ncard := by
      unfold I
      rw [Set.ncard_image_of_injOn hinj, Set.ncard_coe_finset, Finset.card_range]
    _ ≤ S.ncard := by
      refine Set.ncard_le_ncard ?_ hf
      rintro _ ⟨i, hi, rfl⟩
      obtain ⟨hlt, he⟩ := hbase i hi
      let d := (i + 1) ^ 2
      have hd : 0 < d := by unfold d; positivity
      change 2 * d < b i at hlt
      have hb : 1 < b i := by omega
      have hdigit : Nat.digits (b i) (N ^ 2) = [d, 2 * d, d] := by
        have hs : N ^ 2 = d + b i * (2 * d + b i * d) := by
          rw [← he]
          unfold d
          ring
        rw [hs, Nat.digits_add _ hb _ _ (by omega) (.inl hd.ne'),
          Nat.digits_add _ hb _ _ hlt (.inr hd.ne'), Nat.digits_of_lt _ _ hd.ne' (by omega)]
      change b i ≥ 1 ∧ _ ∧ _
      rw [hdigit]
      exact ⟨hb.le, rfl, List.Palindrome.of_reverse_eq rfl⟩

end

open Nat Set Topology Filter

theorem putnam_2002_b5 : ∃ n : ℕ, {b : ℕ | b ≥ 1 ∧ (Nat.digits b n).length = 3 ∧ List.Palindrome (Nat.digits b n)}.ncard ≥ 2002 := by
  exact manyPalindromicBases 2002
