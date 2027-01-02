import Mathlib.NumberTheory.Multiplicity
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

open scoped Nat

/-- The two solutions in the order (a, b, p). -/
def Imo2022p5.answer : Set (ℕ × ℕ × ℕ) := {(2, 2, 2), (3, 4, 3)}

export Imo2022p5 (answer)

-- Pair the factors p - j and p + j. Each pair contributes at most p².
private theorem factorial_pairs (p i : ℕ) (hi : i < p) :
    (p + i)! ≤ (p - i - 1)! * p * (p ^ 2) ^ i := by
  induction i with
  | zero =>
    simp only [add_zero, Nat.sub_zero, pow_zero, mul_one, mul_comm _ p]
    exact (Nat.mul_factorial_pred (by omega : p ≠ 0)).symm.le
  | succ i ih =>
    have hpair : (p + i + 1) * (p - i - 1) ≤ p ^ 2 := by
      have he : p - i - 1 + (i + 1) = p := by omega
      nlinarith [congrArg (fun x => (p + i + 1) * x) he]
    have hf : (p - i - 1)! = (p - i - 1) * (p - (i + 1) - 1)! := by
      rw [← Nat.mul_factorial_pred (by omega : p - i - 1 ≠ 0)]
      rw [show p - i - 1 - 1 = p - (i + 1) - 1 by omega]
    rw [← Nat.add_assoc, Nat.factorial_succ, pow_succ]
    refine (Nat.mul_le_mul_left _ (ih (by omega))).trans ?_
    rw [hf]
    calc
      _ = (p - (i + 1) - 1)! * p * (p ^ 2) ^ i * ((p + i + 1) * (p - i - 1)) := by ring
      _ ≤ _ := by
        rw [← mul_assoc _ ((p ^ 2) ^ i) (p ^ 2)]
        exact Nat.mul_le_mul_left _ hpair

private theorem factorial_upper {b p : ℕ} (hp : 2 ≤ p) (hb : b < 2 * p) :
    b ! + p < (p ^ 2) ^ p := by
  have hf := (Nat.factorial_le (show b ≤ p + (p - 1) by omega)).trans
    (factorial_pairs p (p - 1) (by omega))
  rw [show p - (p - 1) - 1 = 0 by omega, Nat.factorial_zero, one_mul] at hf
  have hpow : 2 ≤ (p ^ 2) ^ (p - 1) := by
    have ht := Nat.pow_le_pow_right (show 0 < p ^ 2 by positivity) (show 1 ≤ p - 1 by omega)
    rw [pow_one] at ht
    nlinarith
  have he : (p ^ 2) ^ p = (p ^ 2) ^ (p - 1) * p ^ 2 := by
    rw [← pow_succ, Nat.sub_add_cancel (by omega : 1 ≤ p)]
  rw [he]
  have hge : p * 2 ≤ p ^ 2 := by nlinarith
  nlinarith [Nat.mul_le_mul_left ((p ^ 2) ^ (p - 1)) hge]

-- A factor of a no larger than b divides b!, hence also p.
private theorem force_base {a b p : ℕ} (ha : 0 < a) (hb : 0 < b) (hp : p.Prime)
    (he : a ^ p = b ! + p) : a = p ∧ p ≤ b ∧ b < 2 * p := by
  have hp2 := hp.two_le
  have small (d : ℕ) (hd : d ∣ a) (hdb : d ≤ b) : d = 1 ∨ d = p := by
    have hd' := hd.trans (dvd_pow_self a hp.ne_zero)
    rw [he] at hd'
    exact hp.eq_one_or_self_of_dvd d
      ((Nat.dvd_add_right (Nat.dvd_factorial (Nat.pos_of_dvd_of_pos hd ha) hdb)).mp hd')
  have hpb : p ≤ b := by
    by_contra! h
    have hba : b < a := by
      by_contra! hab
      rcases small a (dvd_refl _) hab with rfl | rfl
      · rw [one_pow] at he
        omega
      · omega
    have h1 : b ! + 1 ≤ a ^ b :=
      Nat.lt_of_le_of_lt (Nat.factorial_le_pow b) (Nat.pow_lt_pow_left hba hb.ne')
    have h2 : p - b + 1 ≤ a ^ (p - b) :=
      (Nat.lt_two_pow_self).trans_le (Nat.pow_le_pow_left (by omega : 2 ≤ a) _)
    have hmul := Nat.mul_le_mul h1 h2
    rw [← pow_add, Nat.add_sub_of_le h.le, he] at hmul
    nlinarith [Nat.mul_le_mul_left (p - b) (Nat.self_le_factorial b),
      show b + (p - b) = p by omega]
  have hpa : p ∣ a := hp.dvd_of_dvd_pow
    (show p ∣ a ^ p by rw [he]; exact dvd_add (Nat.dvd_factorial hp.pos hpb) (dvd_refl _))
  have hbp : b < 2 * p := by
    by_contra! h
    have hd : p ^ 2 ∣ (2 * p)! := by
      rw [← Nat.mul_factorial_pred (by omega : 2 * p ≠ 0), sq]
      exact Nat.mul_dvd_mul (dvd_mul_left p 2) (Nat.dvd_factorial hp.pos (by omega))
    have hd' := (pow_dvd_pow_of_dvd hpa 2).trans (pow_dvd_pow a hp2)
    rw [he] at hd'
    have hh := (Nat.dvd_add_right (hd.trans (Nat.factorial_dvd_factorial h))).mp hd'
    have := Nat.le_of_dvd hp.pos hh
    nlinarith
  refine ⟨?_, hpb, hbp⟩
  have halt : a < p ^ 2 := by
    by_contra! h
    exact (factorial_upper hp2 hbp).not_ge (by rw [← he]; exact Nat.pow_le_pow_left h p)
  obtain ⟨d, hd⟩ := hpa
  have hdp : d < p := by
    by_contra! h
    nlinarith
  rcases small d (by rw [hd]; exact dvd_mul_left _ _) (by omega) with h | h
  · simpa [h] using hd
  · omega

private theorem even_factors (k : ℕ) : 2 ^ k ∣ (2 * k)! := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [pow_succ', show 2 * (k + 1) = 2 * k + 1 + 1 by omega, Nat.factorial_succ]
    exact Nat.mul_dvd_mul (by omega) (ih.trans (Nat.factorial_dvd_factorial (by omega)))

private theorem cube_lt_pow (j : ℕ) (hj : 16 ≤ j) : (2 * j) ^ 3 < 2 ^ j := by
  induction j, hj using Nat.le_induction with
  | base => decide
  | succ i hi ih =>
    have ht := Nat.pow_le_pow_left (show 4 * (2 * (i + 1)) ≤ 5 * (2 * i) by omega) 3
    rw [pow_succ 2 i]
    nlinarith

-- The even factors of b! already force a large power of two. Lifting the
-- exponent bounds twice this power by (p + 1)(p - 1)², a contradiction for p ≥ 31.
private theorem prime_bound {p b : ℕ} (hp : p.Prime) (hpb : p ≤ b)
    (he : p ^ p = b ! + p) : p < 31 := by
  by_contra! h
  obtain ⟨k, hk⟩ := hp.odd_of_ne_two (by omega)
  have hodd : ¬2 ∣ p := by omega
  have hsplit : b ! = p * (p ^ (p - 1) - 1) := by
    rw [Nat.mul_sub, ← pow_succ', Nat.sub_add_cancel (by omega : 1 ≤ p), he]
    omega
  have hv := padicValNat.pow_two_sub_one hp.one_lt hodd
    (by omega : p - 1 ≠ 0) (show Even (p - 1) from ⟨k, by omega⟩)
  have hpow : 2 ^ k ∣ b ! :=
    (even_factors k).trans (Nat.factorial_dvd_factorial (by omega))
  have hval := (padicValNat_dvd_iff_le (Nat.factorial_ne_zero b)).mp hpow
  have hn : p ^ (p - 1) - 1 ≠ 0 := by
    intro hz
    rw [hz, mul_zero] at hsplit
    exact Nat.factorial_ne_zero _ hsplit
  rw [hsplit, padicValNat.mul hp.ne_zero hn, padicValNat.eq_zero_of_not_dvd hodd] at hval
  have hbound (n : ℕ) (hn : n ≠ 0) : 2 ^ padicValNat 2 n ≤ n :=
    Nat.le_of_dvd (Nat.pos_of_ne_zero hn) pow_padicValNat_dvd
  have h1 := hbound (p + 1) (by omega)
  have h2 := hbound (p - 1) (by omega)
  have ht : 2 ^ (k + 1) ≤ (p + 1) ^ 3 := by
    calc
      _ ≤ 2 ^ (padicValNat 2 (p + 1) + padicValNat 2 (p - 1) +
          padicValNat 2 (p - 1)) := Nat.pow_le_pow_right (by decide) (by omega)
      _ ≤ (p + 1) * (p + 1) * (p + 1) := by
        rw [pow_add, pow_add]
        exact Nat.mul_le_mul (Nat.mul_le_mul h1 (by omega)) (by omega)
      _ = _ := by ring
  rw [show p + 1 = 2 * (k + 1) by omega] at ht
  exact (cube_lt_pow (k + 1) (by omega)).not_ge ht

theorem imo2022p5 : {(a, b, p) | 0 < a ∧ 0 < b ∧ 0 < p ∧ Nat.Prime p ∧ a ^ p = b ! + p} = answer := by
  ext ⟨a, b, p⟩
  constructor
  · rintro ⟨ha, hb, _, hp, he⟩
    obtain ⟨rfl, hpb, _⟩ := force_base ha hb hp he
    have hlt := prime_bound hp hpb he
    have hd : a ! ∣ a ^ a - a := by
      rw [he, Nat.add_sub_cancel]
      exact Nat.factorial_dvd_factorial hpb
    -- The divisibility test leaves only 2, 3 and 5.
    have sieve : ∀ i : Fin 31, 2 ≤ i.val → i.val ! ∣ i.val ^ i.val - i.val →
        i.val = 2 ∨ i.val = 3 ∨ i.val = 5 := by decide
    rcases sieve ⟨a, hlt⟩ hp.two_le hd with h | h | h <;> change a = _ at h <;> subst a
    · have hb2 : b = 2 := (Nat.factorial_inj' (Or.inr (by decide : 1 < 2))).mp (by
        norm_num at he ⊢
        omega)
      subst b
      exact Set.mem_insert _ _
    · have hb4 : b = 4 := (Nat.factorial_inj' (Or.inr (by decide : 1 < 4))).mp (by
        norm_num [Nat.factorial] at he ⊢
        omega)
      subst b
      exact Set.mem_insert_of_mem _ rfl
    · have h6 : 6 ! < b ! := by norm_num [Nat.factorial] at he ⊢; omega
      have h7 : b ! < 7 ! := by norm_num [Nat.factorial] at he ⊢; omega
      have := (Nat.factorial_lt (by decide : 0 < 6)).mp h6
      have := (Nat.factorial_lt hb).mp h7
      omega
  · intro h
    change (a, b, p) = (2, 2, 2) ∨ (a, b, p) = (3, 4, 3) at h
    rcases h with h | h <;> cases h <;> decide
