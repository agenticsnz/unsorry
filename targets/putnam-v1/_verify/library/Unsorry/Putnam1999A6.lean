import Mathlib

section

private lemma primeStep (p m : ℕ) (hp : p.Prime) (hm : 1 ≤ m) :
    (p : ℤ) ∣ (2:ℤ)^((p-1)*m) * (2^((p-1)*m)-1) := by
  by_cases h : p ∣ 2
  · have he := ((Nat.dvd_prime Nat.prime_two).mp h).resolve_left hp.ne_one
    subst p
    apply dvd_mul_of_dvd_left
    simpa using (pow_dvd_pow (2:ℤ) hm)
  have mode := (Nat.ModEq.pow_card_sub_one_eq_one hp
    (hp.coprime_iff_not_dvd.mpr h).symm).pow m
  rw [← pow_mul, one_pow] at mode
  apply dvd_mul_of_dvd_right
  exact_mod_cast mode.symm.dvd

private lemma multiples72 (b : ℕ → ℝ) (h1 : b 1 = 1)
    (step : ∀ i ≥ 1, b (i+1) = b i * (2^i * (2^i - 1))) :
    ∀ n : ℕ, 1 ≤ n → ∃ k : ℤ, b n = k * (n:ℝ) := by
  have carry (d j l : ℕ) (hj : 1 ≤ j) (hjl : j ≤ l)
      (h : ∃ k : ℤ, b j = k * (d:ℝ)) : ∃ k : ℤ, b l = k * (d:ℝ) := by
    induction l, hjl using Nat.le_induction with
    | base => exact h
    | succ i hi ih =>
      obtain ⟨k,hk⟩ := ih
      refine ⟨k * (2^i * (2^i-1)), ?_⟩
      rw [step i (hj.trans hi), hk]
      push_cast
      ring
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    by_cases h : n = 1
    · exact ⟨1, by simp [h,h1]⟩
    obtain ⟨p,hp,hpn⟩ := Nat.exists_prime_and_dvd h
    obtain ⟨m, rfl⟩ := hpn
    have hm : 1 ≤ m := Nat.pos_of_ne_zero (by intro h; simp [h] at hn)
    have hle : m ≤ (p-1)*m := Nat.le_mul_of_pos_left _ (by have := hp.one_lt; omega)
    have he : (p-1)*m + m = p*m := by rw [← Nat.succ_mul, Nat.succ_eq_add_one, Nat.sub_one_add_one hp.ne_zero]
    obtain ⟨k,hk⟩ := carry m m ((p-1)*m) hm hle (ih m (by omega) hm)
    obtain ⟨v,hv⟩ := primeStep p m hp hm
    apply carry (p*m) ((p-1)*m+1) _ (by omega) (by omega)
    refine ⟨k*v, ?_⟩
    rw [step _ (by omega), hk]
    have hv' := congrArg (fun x : ℤ => (x:ℝ)) hv
    push_cast at hv' ⊢
    rw [hv']
    ring

end

open Filter Topology Metric

theorem putnam_1999_a6 (a : ℤ → ℝ)
(ha1 : a 1 = 1)
(ha2 : a 2 = 2)
(ha3 : a 3 = 24)
(hange4 : ∀ n : ℕ, n ≥ 4 → a n = (6 * (a (n - 1))^2 * (a (n - 3)) - 8 * (a (n - 1)) * (a (n - 2))^2)/(a (n - 2) * a (n - 3)))
: ∀ n, n ≥ 1 → (∃ k : ℤ, a n = k * n) := by
  let b (n : ℕ) := a n
  let R (i : ℕ) : ℝ := 2^i * (2^i-1)
  have h1 : b 1 = 1 := by simpa [b] using ha1
  have h2 : b 2 = 2 := by simpa [b] using ha2
  have h3 : b 3 = 24 := by simpa [b] using ha3
  have aux (n : ℕ) (hn : n ≥ 1) : 0 < b n ∧ b (n+1) = b n * R n := by
    induction n using Nat.strong_induction_on with
    | h n ih =>
      by_cases hl : n < 3
      · interval_cases n <;> norm_num [h1, h2, h3, R]
      obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le (show 3 ≤ n by omega)
      rw [add_comm 3 k] at *
      obtain ⟨hpos,u⟩ := ih (k+1) (by omega) (by omega)
      obtain ⟨hpos',v⟩ := ih (k+2) (by omega) (by omega)
      have hr : 0 < R (k+2) := by
        unfold R
        have := one_lt_pow₀ (by norm_num : (1:ℝ) < 2) (by omega : k+2 ≠ 0)
        exact mul_pos (by positivity) (sub_pos.mpr this)
      refine ⟨v.symm ▸ mul_pos hpos' hr, ?_⟩
      have recu : b (k+4) = (6 * b (k+3)^2 * b (k+1) - 8 * b (k+3) * b (k+2)^2) /
          (b (k+2) * b (k+1)) := by
        have hh := hange4 (k+4) (by omega)
        rw [show ((↑(k+4 : ℕ) : ℤ)-1) = ↑(k+3 : ℕ) by omega,
          show ((↑(k+4 : ℕ) : ℤ)-2) = ↑(k+2 : ℕ) by omega,
          show ((↑(k+4 : ℕ) : ℤ)-3) = ↑(k+1 : ℕ) by omega] at hh
        exact hh
      have rid : R (k+3) = 6*R (k+2) - 8*R (k+1) := by
        simp only [R, pow_add]
        ring
      rw [recu, div_eq_iff (mul_pos hpos' hpos).ne', rid, v, u]
      ring
  intro n hn
  obtain ⟨m, rfl⟩ := Int.eq_ofNat_of_zero_le (show 0 ≤ n by omega)
  obtain ⟨k,hk⟩ := multiples72 b h1 (fun i hi => (aux i hi).2) m (by omega)
  refine ⟨k, ?_⟩
  simpa [b] using hk
