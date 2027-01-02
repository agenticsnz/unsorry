import Mathlib

open Filter Topology

theorem putnam_1991_b4 (p : ℕ)
(podd : Odd p)
(pprime : Prime p)
: (∑ j : Fin (p + 1), (p.choose j) * ((p + j).choose j)) ≡ (2 ^ p + 1) [MOD (p ^ 2)] := by
  have hp : 0 < p := podd.pos
  have hp' : Nat.Prime p := Nat.prime_iff.mpr pprime
  -- In Vandermonde's expansion every interior index supplies two factors of p.
  have term (j : ℕ) (hj : j ≤ p) :
      p.choose j * (p + j).choose j ≡
        p.choose j + (if j = p then 1 else 0) [MOD p ^ 2] := by
    rw [Nat.add_choose_eq, Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk, Finset.mul_sum]
    calc
      _ ≡ ∑ k ∈ Finset.range (j + 1),
            ((if k = 0 then p.choose j else 0) + if k = p then 1 else 0) [MOD p ^ 2] := by
        apply Nat.ModEq.sum
        intro k hk
        dsimp only
        have hkj := Nat.le_of_lt_succ (Finset.mem_range.mp hk)
        by_cases h0 : k = 0
        · subst k
          simp [hp.ne, Nat.ModEq.refl]
        by_cases he : k = p
        · have hje : j = p := by omega
          subst k j
          simp [hp.ne', Nat.ModEq.refl]
        rw [if_neg h0, if_neg he, zero_add, Nat.modEq_zero_iff_dvd, sq]
        have hpk := hp'.dvd_choose_self h0 (by omega : k < p)
        by_cases hje : j = p
        · subst j
          rw [Nat.choose_self, one_mul]
          exact mul_dvd_mul hpk (hp'.dvd_choose_self (by omega) (by omega))
        · exact mul_dvd_mul (hp'.dvd_choose_self (by omega) (by omega))
            (dvd_mul_of_dvd_left hpk _)
      _ = _ := by
        rw [Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.sum_ite_eq']
        simp [Finset.mem_range, show p < j + 1 ↔ j = p by omega]
  rw [Fin.sum_univ_eq_sum_range (fun j => p.choose j * (p + j).choose j)]
  calc
    _ ≡ ∑ j ∈ Finset.range (p + 1), (p.choose j + if j = p then 1 else 0) [MOD p ^ 2] :=
      Nat.ModEq.sum fun j hj => term j (Nat.le_of_lt_succ (Finset.mem_range.mp hj))
    _ = _ := by simp [Finset.sum_add_distrib, Nat.sum_range_choose]
