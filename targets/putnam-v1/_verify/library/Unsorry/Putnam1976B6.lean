import Mathlib

open Polynomial Filter Topology ProbabilityTheory MeasureTheory

open ArithmeticFunction

private lemma odd_sigma_square (d : ℕ) (hd : Odd d) (hs : Odd (sigma 1 d)) :
    ∃ m : ℕ, d = m ^ 2 := by
  induction d using Nat.recOnPosPrimePosCoprime with
  | zero => simp at hd
  | one => exact ⟨1, by simp⟩
  | prime_pow p n hp hn =>
    have ho := (Nat.odd_pow_iff hn.ne').mp hd
    rw [sigma_one_apply_prime_pow hp, Finset.odd_sum_iff_odd_card_odd,
      Finset.filter_true_of_mem (fun j _ => ho.pow), Finset.card_range,
      Nat.odd_add_one] at hs
    obtain ⟨k, rfl⟩ := Nat.not_odd_iff_even.mp hs
    exact ⟨p ^ k, by rw [pow_add, sq]⟩
  | coprime a b _ _ hab ia ib =>
    rw [Nat.odd_mul] at hd
    rw [isMultiplicative_sigma.map_mul_of_coprime hab, Nat.odd_mul] at hs
    obtain ⟨m, hm⟩ := ia hd.1 hs.1
    obtain ⟨n, hn⟩ := ib hd.2 hs.2
    exact ⟨m * n, by rw [hm, hn, mul_pow]⟩

private lemma sq_residue (x : ℕ) : x ^ 2 % 4 = 0 ∨ x ^ 2 % 4 = 1 := by
  rw [Nat.pow_mod]
  have h := Nat.mod_lt x (by decide : 0 < 4)
  interval_cases x % 4 <;> decide

theorem putnam_1976_b6 (σ : ℕ → ℤ)
(hσ : σ = fun N : ℕ => ∑ d ∈ Nat.divisors N, (d : ℤ))
(quasiperfect : ℕ → Prop)
(quasiperfect_def : ∀ N, quasiperfect N ↔ σ N = 2*N + 1)
: ∀ N : ℕ, quasiperfect N → ∃ m : ℤ, Odd m ∧ m^2 = N := by
  intro N hN
  have h : sigma 1 N = 2 * N + 1 := by
    have hh := (quasiperfect_def N).mp hN
    rw [hσ] at hh
    rw [sigma_one_apply]
    change (∑ d ∈ N.divisors, (d : ℤ)) = _ at hh
    apply Nat.cast_injective (R := ℤ)
    push_cast
    exact hh
  have hp : N ≠ 0 := by
    rintro rfl
    simp at h
  obtain ⟨k, d, hd, rfl⟩ := Nat.exists_eq_two_pow_mul_odd hp
  rw [isMultiplicative_sigma.map_mul_of_coprime
    ((Nat.coprime_two_left.mpr hd).pow_left k)] at h
  have hs : Odd (sigma 1 d) := by
    have ht : Odd (sigma 1 (2 ^ k) * sigma 1 d) := by
      rw [h]
      exact ⟨_, rfl⟩
    exact (Nat.odd_mul.mp ht).2
  obtain ⟨m, hm⟩ := odd_sigma_square d hd hs
  have hk : k = 0 := by
    let M := sigma 1 (2 ^ k)
    have hM : M + 1 = 2 * 2 ^ k := by
      unfold M
      rw [sigma_one_apply_prime_pow Nat.prime_two, ← pow_succ']
      simpa using geom_sum_mul_add (1 : ℕ) (k + 1)
    have eq : M * sigma 1 d = (M + 1) * d + 1 := by
      rw [hM, mul_assoc]
      exact h
    have sqM : IsSquare (-1 : ZMod M) := by
      have hz := congrArg (Nat.cast : ℕ → ZMod M) eq
      rw [hm] at hz
      simp only [Nat.cast_mul, Nat.cast_add, Nat.cast_pow, Nat.cast_one, ZMod.natCast_self,
        zero_mul, zero_add, one_mul] at hz
      refine ⟨m, ?_⟩
      rw [← sq]
      exact (eq_neg_of_add_eq_zero_left hz.symm).symm
    obtain ⟨x, y, hxy⟩ := Nat.eq_sq_add_sq_of_isSquare_mod_neg_one sqM
    cases k with
    | zero => rfl
    | succ j =>
      rw [pow_succ, show 2 * (2 ^ j * 2) = 4 * 2 ^ j by ring] at hM
      have := sq_residue x
      have := sq_residue y
      omega
  rw [hk, pow_zero, one_mul, hm]
  refine ⟨m, ?_, by norm_cast⟩
  rw [hm] at hd
  exact_mod_cast (Nat.odd_pow_iff (by decide : 2 ≠ 0)).mp hd
