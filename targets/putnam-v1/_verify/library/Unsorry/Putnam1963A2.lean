import Mathlib

open Topology Filter

theorem putnam_1963_a2 (f : ℕ → ℕ)
(hfpos : ∀ n, f n > 0)
(hfinc : StrictMonoOn f (Set.Ici 1))
(hf2 : f 2 = 2)
(hfmn : ∀ m n, m > 0 → n > 0 → IsRelPrime m n → f (m * n) = f m * f n)
: ∀ n > 0, f n = n := by
  have hstep : ∀ a b : ℕ, 1 ≤ a → a ≤ b → f a + (b - a) ≤ f b := by
    intro a b ha hab
    induction b, hab using Nat.le_induction with
    | base => omega
    | succ b hab ih =>
      have hlt : f b < f (b + 1) := hfinc (by show 1 ≤ b; omega) (by show 1 ≤ b + 1; omega) (by omega)
      omega
  have hge : ∀ n ≥ 1, n ≤ f n := by
    intro n hn
    have h1 : 1 ≤ f 1 := hfpos 1
    have := hstep 1 n le_rfl hn
    omega
  have hf1 : f 1 = 1 := by
    have hlt : f 1 < f 2 := hfinc (by show 1 ≤ 1; omega) (by show 1 ≤ 2; omega) (by omega)
    have h1 := hfpos 1
    omega
  have hrel : ∀ a b : ℕ, Nat.Coprime a b → IsRelPrime a b := by
    intro a b h d hd1 hd2
    have h1 : d = 1 := Nat.eq_one_of_dvd_coprimes h hd1 hd2
    rw [h1]
    exact isUnit_one
  have hf3 : f 3 = 3 := by
    have hcop23 : IsRelPrime (2 : ℕ) 3 := hrel 2 3 (by decide)
    have hcop25 : IsRelPrime (2 : ℕ) 5 := hrel 2 5 (by decide)
    have hcop29 : IsRelPrime (2 : ℕ) 9 := hrel 2 9 (by decide)
    have hcop35 : IsRelPrime (3 : ℕ) 5 := hrel 3 5 (by decide)
    have hf6 : f 6 = 2 * f 3 := by
      have := hfmn 2 3 (by omega) (by omega) hcop23
      simpa [hf2] using this
    have hf5_lt : f 5 < f 6 := hfinc (by show 1 ≤ 5; omega) (by show 1 ≤ 6; omega) (by omega)
    have hf10 : f 10 = 2 * f 5 := by
      have := hfmn 2 5 (by omega) (by omega) hcop25
      simpa [hf2] using this
    have hf9_lt : f 9 < f 10 := hfinc (by show 1 ≤ 9; omega) (by show 1 ≤ 10; omega) (by omega)
    have hf18 : f 18 = 2 * f 9 := by
      have := hfmn 2 9 (by omega) (by omega) hcop29
      simpa [hf2] using this
    have hf15 : f 15 = f 3 * f 5 := by
      have := hfmn 3 5 (by omega) (by omega) hcop35
      simpa using this
    have hf5_ge : f 3 + 2 ≤ f 5 := by simpa using hstep 3 5 (by omega) (by omega)
    have hf18_ge : f 15 + 3 ≤ f 18 := by simpa using hstep 15 18 (by omega) (by omega)
    have hf3_ge : 3 ≤ f 3 := hge 3 (by omega)
    nlinarith
  have hf6 : f 6 = 6 := by
    have hcop23 : IsRelPrime (2 : ℕ) 3 := hrel 2 3 (by decide)
    have := hfmn 2 3 (by omega) (by omega) hcop23
    simpa [hf2, hf3] using this
  intro n hn
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    by_cases hle6 : n ≤ 6
    · have h1 := hge n hn
      have h2 := hstep n 6 hn hle6
      omega
    · let m : ℕ := n - 1
      let k : ℕ := if (m / 2 + 1) % 2 = 1 then m / 2 + 1 else m / 2 + 2
      have hk_odd : k % 2 = 1 := by dsimp only [k]; split_ifs <;> omega
      have hk_pos : k > 0 := by dsimp only [k]; split_ifs <;> omega
      have hk_lt : k < n := by dsimp only [k, m]; split_ifs <;> omega
      have hn_le_2k : n ≤ 2 * k := by dsimp only [k, m]; split_ifs <;> omega
      have hcop : IsRelPrime (2 : ℕ) k :=
        hrel 2 k (Nat.coprime_two_left.mpr (Nat.odd_iff.mpr hk_odd))
      have hfk : f k = k := ih k hk_lt hk_pos
      have hf2k : f (2 * k) = 2 * k := by
        rw [hfmn 2 k (by omega) hk_pos hcop, hf2, hfk]
      have h1 := hge n hn
      have h2 := hstep n (2 * k) hn hn_le_2k
      omega
