import Mathlib

open Set Function Metric
abbrev putnam_1998_b4_solution : Set (ℕ × ℕ) := {nm | let ⟨n,m⟩ := nm; multiplicity 2 n ≠ multiplicity 2 m}

theorem putnam_1998_b4 (quantity : ℕ → ℕ → ℤ)
  (hquantity : quantity = fun n m => ∑ i ∈ Finset.range (m * n), (-1)^(i/m + i/n))
  (n m : ℕ)
  (hnm : n > 0 ∧ m > 0) :
  quantity n m = 0 ↔ ⟨n, m⟩ ∈ putnam_1998_b4_solution := by
  change quantity n m = 0 ↔ multiplicity 2 n ≠ multiplicity 2 m
  let f (a b i : ℕ) : ℤ := (-1)^(i/b + i/a)
  have formula (a b : ℕ) : quantity a b = ∑ i ∈ Finset.range (b*a), f a b i := by
    rw [hquantity]
  -- Reversing a row of b blocks of length a complements the block number.
  have complement (a b i : ℕ) (ha : 0 < a) (hi : i < a*b) :
      i/a + (a*b-1-i)/a + 1 = b := by
    let j := a*b-1-i
    have hij : i+j+1 = a*b := by unfold j; omega
    have aux (x : ℕ) := Nat.div_add_mod x a
    have hu := Nat.mod_lt i ha
    have hv := Nat.mod_lt j ha
    change i/a + j/a + 1 = b
    rcases lt_trichotomy (i/a+j/a+1) b with h|h|h
    · have hle := Nat.mul_le_mul_left a h
      nlinarith [aux i, aux j]
    · exact h
    · have hle := Nat.mul_le_mul_left a (show b ≤ i/a+j/a by omega)
      nlinarith [aux i, aux j, Nat.zero_le (i%a), Nat.zero_le (j%a)]
  have different (a b : ℕ) (h : Odd (a+b)) : multiplicity 2 a ≠ multiplicity 2 b := by
    obtain ⟨t, ht⟩ := h
    intro e
    have hd : (¬2 ∣ a) ↔ (¬2 ∣ b) := by rw [← multiplicity_eq_zero, ← multiplicity_eq_zero, e]
    omega
  have opposite (a b : ℕ) (ha : 0 < a) (hb : 0 < b) (h : Odd (a+b)) :
      quantity a b = 0 := by
    have flip (i : ℕ) (hi : i ∈ Finset.range (b*a)) : f a b (b*a-1-i) = -f a b i := by
      rw [Finset.mem_range] at hi
      have x := complement b a i hb hi
      have y := complement a b i ha (by rwa [mul_comm])
      rw [mul_comm a b] at y
      let j := b*a-1-i
      have e : j/b + j/a + (i/b + i/a) + 2 = a+b := by unfold j; omega
      have p : f a b j * f a b i = -1 := by
        have he : ((-1 : ℤ) ^ (j/b + j/a + (i/b + i/a) + 2)) = -1 := by
          rw [e, h.neg_one_pow]
        rw [pow_add, neg_one_sq, mul_one, pow_add] at he
        exact he
      have sqf : f a b i * f a b i = 1 := by
        unfold f
        rw [← sq, ← pow_mul, mul_comm, pow_mul, neg_one_sq, one_pow]
      change f a b j = -f a b i
      calc
        _ = (f a b j * f a b i) * f a b i := by rw [mul_assoc, sqf, mul_one]
        _ = _ := by rw [p, neg_one_mul]
    rw [formula]
    have hs := Finset.sum_range_reflect (f a b) (b*a)
    rw [Finset.sum_congr rfl flip, Finset.sum_neg_distrib] at hs
    omega
  -- Doubling both inputs repeats every sign twice. The second half
  -- then differs from the first by the fixed factor (-1)^(a+b).
  have twice (a b : ℕ) (ha : 0 < a) (hb : 0 < b) :
      quantity (2*a) (2*b) = 2 * (quantity a b + (-1)^(a+b) * quantity a b) := by
    have pair (r : ℕ) : (∑ i ∈ Finset.range (2*r), f (2*a) (2*b) i) =
        2 * ∑ i ∈ Finset.range r, f a b i := by
      induction r with
      | zero => simp
      | succ r ih =>
        rw [Nat.mul_succ, Finset.sum_range_succ, Finset.sum_range_succ, ih,
          Finset.sum_range_succ]
        have dup (i : ℕ) (hi : i/2 = r) : f (2*a) (2*b) i = f a b r := by
          unfold f
          rw [← Nat.div_div_eq_div_mul, ← Nat.div_div_eq_div_mul i 2 a, hi]
        rw [dup (2*r+1) (by omega), dup (2*r) (by omega)]
        ring
    rw [formula, show 2*b*(2*a) = 2*(b*a+b*a) by ring, pair,
      Finset.sum_range_add, formula a b, Finset.mul_sum]
    congr 2
    refine Finset.sum_congr rfl fun i _ => ?_
    unfold f
    rw [Nat.mul_add_div hb, mul_comm b a, Nat.mul_add_div ha,
      show a+i/b+(b+i/a) = a+b+(i/b+i/a) by omega, pow_add]
  induction n using Nat.strong_induction_on generalizing m with
  | h n ih =>
    obtain ⟨hn, hm⟩ := hnm
    by_cases odd : Odd (n+m)
    · exact iff_of_true (opposite n m hn hm odd) (different n m odd)
    rw [Nat.odd_iff] at odd
    by_cases en : 2 ∣ n
    · have em : 2 ∣ m := by omega
      obtain ⟨a, rfl⟩ := en
      obtain ⟨b, rfl⟩ := em
      have ha : 0 < a := by omega
      have hb : 0 < b := by omega
      have recEq : quantity a b = 0 ↔ multiplicity 2 a ≠ multiplicity 2 b :=
        ih a (by omega) b ⟨ha,hb⟩
      have hp := Nat.prime_iff.mp Nat.prime_two
      rw [multiplicity_mul hp (Nat.finiteMultiplicity_iff.mpr ⟨by decide, hn⟩),
        multiplicity_mul hp (Nat.finiteMultiplicity_iff.mpr ⟨by decide, hm⟩),
        ne_eq, Nat.add_left_cancel_iff, ← ne_eq, ← recEq, twice a b ha hb]
      rcases Nat.even_or_odd (a+b) with h | h
      · rw [h.neg_one_pow]
        omega
      · rw [opposite a b ha hb h]
        simp
    · have em : ¬2 ∣ m := by omega
      have hmod : (quantity n m : ZMod 2) = (m : ZMod 2) * n := by
        rw [hquantity]
        simp [show (-1 : ZMod 2) = 1 by decide]
      have nonzero : quantity n m ≠ 0 := by
        intro h
        rw [h, Int.cast_zero] at hmod
        exact mul_ne_zero (mt (ZMod.natCast_eq_zero_iff m 2).mp em)
          (mt (ZMod.natCast_eq_zero_iff n 2).mp en) hmod.symm
      rw [multiplicity_eq_zero.mpr en, multiplicity_eq_zero.mpr em]
      simp [nonzero]
