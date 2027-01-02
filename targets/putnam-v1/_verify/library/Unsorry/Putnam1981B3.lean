import Mathlib

open Topology Filter Set Polynomial Function

theorem putnam_1981_b3 (P : ℕ → Prop)
    (hP : ∀ n, P n ↔
      ∀ p : ℕ, (Nat.Prime p ∧ p ∣ n^2 + 3) →
        ∃ k : ℕ, (p : ℤ) ∣ (k : ℤ)^2 + 3 ∧ k^2 < n) :
    ∀ n : ℕ, ∃ m : ℕ, (m : ℤ) > n ∧ P m := by
  have start : P 3 := by
    apply (hP 3).mpr
    rintro p ⟨hp, hd⟩
    rw [show 3^2 + 3 = (2 : ℕ)^2 * 3 by decide] at hd
    rcases hp.dvd_mul.mp hd with h | h
    · have e := (Nat.dvd_prime Nat.prime_two).mp (hp.dvd_of_dvd_pow h)
      have he := e.resolve_left hp.ne_one
      subst p
      exact ⟨1, by decide, by decide⟩
    · have he := ((Nat.dvd_prime Nat.prime_three).mp h).resolve_left hp.ne_one
      subst p
      exact ⟨0, by decide, by decide⟩
  have lift (u : ℕ) (hu : P (u+1)) : P (u*(u+1)+3) := by
    apply (hP _).mpr
    rintro p ⟨hp, hd⟩
    have factor : (u*(u+1)+3)^2+3 = (u^2+3)*((u+1)^2+3) := by ring
    rw [factor] at hd
    rcases hp.dvd_mul.mp hd with h | h
    · refine ⟨u, ?_, by nlinarith⟩
      exact_mod_cast h
    · obtain ⟨k, hk, lt⟩ := (hP _).mp hu p ⟨hp, h⟩
      exact ⟨k, hk, lt.trans (by nlinarith)⟩
  intro n
  suffices ∃ m : ℕ, n < m ∧ P m by
    obtain ⟨m, hm, hp⟩ := this
    exact ⟨m, by exact_mod_cast hm, hp⟩
  induction n with
  | zero => exact ⟨3, by decide, start⟩
  | succ n ih =>
    obtain ⟨m, hm, hp⟩ := ih
    cases m with
    | zero => omega
    | succ u => exact ⟨u*(u+1)+3, by nlinarith, lift u hp⟩
