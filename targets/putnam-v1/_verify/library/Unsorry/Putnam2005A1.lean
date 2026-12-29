import Mathlib

section

private def weight (u : Fin 2 → ℕ) : ℕ := 2 ^ u 0 * 3 ^ u 1

private def representation (n : ℕ) : Prop :=
  ∃ k : ℕ, ∃ a : Fin k → Fin 2 → ℕ, n = ∑ i, weight (a i) ∧
    ∀ i j, i ≠ j → ¬weight (a i) ∣ weight (a j)

private lemma doubleTerms {m : ℕ} (hm : representation m) :
    ∃ k : ℕ, ∃ b : Fin k → Fin 2 → ℕ, 2 * m = ∑ i, weight (b i) ∧
      (∀ i j, i ≠ j → ¬weight (b i) ∣ weight (b j)) ∧
      ∀ i, ∃ t : ℕ, 0 < t ∧ t ≤ m ∧ weight (b i) = 2 * t := by
  obtain ⟨k, a, rfl, ha⟩ := hm
  let b (i : Fin k) : Fin 2 → ℕ := ![a i 0 + 1, a i 1]
  have e (i : Fin k) : weight (b i) = 2 * weight (a i) := by
    simp [weight, b, pow_succ]
    ring
  refine ⟨k, b, ?_, ?_, ?_⟩
  · simp only [e, Finset.mul_sum]
  · intro i j hij h
    rw [e, e] at h
    exact ha i j hij (Nat.dvd_of_mul_dvd_mul_left (by decide : 0 < 2) h)
  · intro i
    refine ⟨weight (a i), by unfold weight; positivity, ?_, e i⟩
    exact Finset.single_le_sum (f := fun i => weight (a i)) (fun _ _ => Nat.zero_le _)
      (Finset.mem_univ i)

private lemma representAll (n : ℕ) : representation n := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases hn : n = 0
    · exact ⟨0, Fin.elim0, by simp [hn], fun i => Fin.elim0 i⟩
    by_cases he : 2 ∣ n
    · obtain ⟨m, rfl⟩ := he
      obtain ⟨k, b, hs, hb, _⟩ := doubleTerms (ih m (by omega))
      exact ⟨k, b, hs, hb⟩
    let d := Nat.log 3 n
    have hlow : 3 ^ d ≤ n := Nat.pow_log_le_self 3 hn
    have hhigh : n < 3 ^ d * 3 := by
      simpa only [d, pow_succ] using Nat.lt_pow_succ_log_self (by decide : 1 < 3) n
    have ho : 3 ^ d % 2 = 1 := Nat.odd_iff.mp ((by decide : Odd (3 : ℕ)).pow)
    let m := (n - 3 ^ d) / 2
    have eq : n = 3 ^ d + 2 * m := by unfold m; omega
    have hlt : m < 3 ^ d := by omega
    obtain ⟨k, b, hs, hb, ht⟩ := doubleTerms (ih m (by omega))
    let c : Fin (k + 1) → Fin 2 → ℕ := Fin.cons ![0, d] b
    have e₀ : weight (c 0) = 3 ^ d := by simp [weight, c]
    have es (i : Fin k) : weight (c i.succ) = weight (b i) := by simp [c]
    refine ⟨k + 1, c, ?_, ?_⟩
    · rw [Fin.sum_univ_succ, e₀]
      simp only [es, ← hs, ← eq]
    · intro i j hij h
      cases i using Fin.cases <;> cases j using Fin.cases
      · exact hij rfl
      · rename_i j
        obtain ⟨t, hp, hle, heq⟩ := ht j
        rw [e₀, es, heq] at h
        have cop : Nat.Coprime (3 ^ d) 2 := Nat.Coprime.pow_left d (by decide)
        exact (not_lt_of_ge (Nat.le_of_dvd hp (cop.dvd_of_dvd_mul_left h))) (hle.trans_lt hlt)
      · rename_i i
        obtain ⟨t, _, _, heq⟩ := ht i
        rw [e₀, es, heq] at h
        have h2 : 2 ∣ 3 ^ d := dvd_trans (dvd_mul_right 2 t) h
        omega
      · rename_i i j
        rw [es, es] at h
        exact hb i j (fun e => hij (congrArg Fin.succ e)) h

end

open Nat

theorem putnam_2005_a1 : ∀ n : ℤ, n > 0 → (∃ k : ℕ, ∃ a : Fin k → Fin 2 → ℕ, n = ∑ i : Fin k, 2^(a i 0)*3^(a i 1) ∧
(∀ i j : Fin k, i ≠ j → ¬(2^(a i 0)*3^(a i 1) ∣ 2^(a j 0)*3^(a j 1)))) := by
  intro n hn
  obtain ⟨k, a, hs, ha⟩ := representAll n.toNat
  refine ⟨k, a, ?_, ha⟩
  unfold weight at hs
  have e := congrArg (fun m : ℕ => (m : ℤ)) hs
  simpa only [Int.toNat_of_nonneg hn.le, Nat.cast_sum, Nat.cast_mul, Nat.cast_pow,
    Nat.cast_ofNat] using e
