import Mathlib

open EuclideanGeometry

private lemma vandermonde_sq (m : ℕ) :
    ∑ r ∈ Finset.range (m + 1), (m.choose r) ^ 2 = (2 * m).choose m := by
  have hv := Nat.add_choose_eq m m m
  rw [Finset.Nat.sum_antidiagonal_eq_sum_range_succ (fun i j => m.choose i * m.choose j) m] at hv
  rw [show 2 * m = m + m by omega, hv]
  refine Finset.sum_congr rfl fun r hr => ?_
  have hle : r ≤ m := Nat.lt_succ_iff.mp (Finset.mem_range.mp hr)
  rw [Nat.choose_symm hle, sq]

private lemma vandermonde_shift (m : ℕ) (hm : 1 ≤ m) :
    ∑ r ∈ Finset.range m, m.choose r * m.choose (r + 1) = (2 * m).choose (m - 1) := by
  have hv := Nat.add_choose_eq m m (m - 1)
  rw [Finset.Nat.sum_antidiagonal_eq_sum_range_succ (fun i j => m.choose i * m.choose j) (m - 1),
    Nat.succ_eq_add_one, Nat.sub_add_cancel hm] at hv
  rw [show 2 * m = m + m by omega, hv]
  refine Finset.sum_congr rfl fun r hr => ?_
  have hlt : r < m := Finset.mem_range.mp hr
  have hle : r + 1 ≤ m := hlt
  have hsym := Nat.choose_symm hle
  rw [show m - (r + 1) = m - 1 - r by omega] at hsym
  rw [hsym]

theorem putnam_1965_a2 :
    ∀ n > 0, ∑ r ∈ Finset.Icc 0 ((n - 1) / 2), ((n - 2 * r) * Nat.choose n r / (n : ℚ)) ^ 2 =
      (Nat.choose (2 * n - 2) (n - 1)) / (n : ℚ) := by
  intro n hn
  cases n with
  | zero => omega
  | succ m =>
    by_cases hm0 : m = 0
    · subst hm0; norm_num
    have hm1 : 1 ≤ m := by omega
    let c : ℕ → ℚ := fun r =>
      (m.choose r : ℚ) - (if r = 0 then 0 else (m.choose (r - 1) : ℚ))
    have hterm_eq : ∀ r : ℕ, r ≤ m + 1 →
        (((m + 1 : ℚ) - 2 * (r : ℚ)) * ((m + 1).choose r : ℚ)) / (m + 1 : ℚ) = c r := by
      intro r hr
      have hm_ne : (m + 1 : ℚ) ≠ 0 := by positivity
      rw [div_eq_iff hm_ne]
      cases r with
      | zero => simp [c]
      | succ k =>
        have hk : k ≤ m := by omega
        have hpas : (m + 1).choose (k + 1) = m.choose k + m.choose (k + 1) :=
          Nat.choose_succ_succ m k
        have habs : (k + 1) * (m + 1).choose (k + 1) = (m + 1) * m.choose k := by
          have := Nat.add_one_mul_choose_eq m k
          linarith [this]
        have hpasQ : ((m + 1).choose (k + 1) : ℚ) = (m.choose k : ℚ) + (m.choose (k + 1) : ℚ) := by
          exact_mod_cast hpas
        have habsQ : ((k : ℚ) + 1) * ((m + 1).choose (k + 1) : ℚ) =
            ((m : ℚ) + 1) * (m.choose k : ℚ) := by
          exact_mod_cast habs
        simp only [c, Nat.succ_ne_zero, ↓reduceIte, Nat.add_sub_cancel, Nat.cast_add, Nat.cast_one]
        linear_combination (m + 1 : ℚ) * hpasQ - 2 * habsQ
    have hsym : ∀ r : ℕ, r ≤ m + 1 → c (m + 1 - r) ^ 2 = c r ^ 2 := by
      intro r hr
      rw [← hterm_eq (m + 1 - r) (by omega), ← hterm_eq r hr, Nat.choose_symm hr,
        Nat.cast_sub hr, Nat.cast_add, Nat.cast_one]
      have : ((m : ℚ) + 1 - 2 * ((m : ℚ) + 1 - (r : ℚ))) =
          -(((m : ℚ) + 1) - 2 * (r : ℚ)) := by ring
      rw [this]; ring
    have hfull_eq_double :
        ∑ r ∈ Finset.range (m + 2), c r ^ 2 =
          2 * ∑ r ∈ Finset.Icc 0 (m / 2), c r ^ 2 := by
      have hhalf_eq : ∑ r ∈ Finset.Icc (m + 1 - m / 2) (m + 1), c r ^ 2 =
          ∑ r ∈ Finset.Icc 0 (m / 2), c r ^ 2 := by
        refine Finset.sum_bij (fun r _ => m + 1 - r) ?_ ?_ ?_ ?_
        · intro r hr; simp only [Finset.mem_Icc] at hr ⊢; omega
        · intro a ha b hb hab; dsimp only at hab; simp only [Finset.mem_Icc] at ha hb; omega
        · intro r hr
          simp only [Finset.mem_Icc] at hr
          exact ⟨m + 1 - r, by simp only [Finset.mem_Icc]; omega, by dsimp only; omega⟩
        · intro r hr
          simp only [Finset.mem_Icc] at hr
          have := hsym r (by omega)
          exact this.symm
      by_cases hodd : m % 2 = 0
      · have hpart : Finset.range (m + 2) =
            Finset.Icc 0 (m / 2) ∪ Finset.Icc (m + 1 - m / 2) (m + 1) := by
          ext r; simp only [Finset.mem_range, Finset.mem_union, Finset.mem_Icc]; omega
        have hdisj : Disjoint (Finset.Icc 0 (m / 2)) (Finset.Icc (m + 1 - m / 2) (m + 1)) := by
          rw [Finset.disjoint_left]; intro r h1 h2
          simp only [Finset.mem_Icc] at h1 h2; omega
        rw [hpart, Finset.sum_union hdisj, hhalf_eq]; ring
      · let mid := m / 2 + 1
        have hmid_zero : c mid = 0 := by
          rw [← hterm_eq mid (by omega)]
          have h2mid : 2 * mid = m + 1 := by omega
          have h2midQ : 2 * (mid : ℚ) = (m : ℚ) + 1 := by exact_mod_cast h2mid
          simp [h2midQ]
        have hpart : Finset.range (m + 2) =
            insert mid (Finset.Icc 0 (m / 2) ∪ Finset.Icc (m + 1 - m / 2) (m + 1)) := by
          ext r
          simp only [Finset.mem_range, Finset.mem_insert, Finset.mem_union, Finset.mem_Icc, mid]
          omega
        have hnotmem : mid ∉ Finset.Icc 0 (m / 2) ∪ Finset.Icc (m + 1 - m / 2) (m + 1) := by
          simp only [Finset.mem_union, Finset.mem_Icc, mid]; omega
        have hdisj : Disjoint (Finset.Icc 0 (m / 2)) (Finset.Icc (m + 1 - m / 2) (m + 1)) := by
          rw [Finset.disjoint_left]; intro r h1 h2
          simp only [Finset.mem_Icc] at h1 h2; omega
        rw [hpart, Finset.sum_insert hnotmem, hmid_zero, zero_pow (by norm_num), zero_add,
          Finset.sum_union hdisj, hhalf_eq]
        ring
    have hfull_eval : ∑ r ∈ Finset.range (m + 2), c r ^ 2 =
        2 * ((2 * m).choose m : ℚ) - 2 * ((2 * m).choose (m - 1) : ℚ) := by
      have hexp : ∀ r : ℕ, c r ^ 2 =
          (m.choose r : ℚ) ^ 2 + (if r = 0 then 0 else (m.choose (r - 1) : ℚ)) ^ 2 -
            2 * ((m.choose r : ℚ) * (if r = 0 then 0 else (m.choose (r - 1) : ℚ))) := fun r => by
        simp only [c]; ring
      rw [Finset.sum_congr rfl fun r _ => hexp r, Finset.sum_sub_distrib, Finset.sum_add_distrib,
        ← Finset.mul_sum]
      have hs1 : ∑ r ∈ Finset.range (m + 2), (m.choose r : ℚ) ^ 2 = ((2 * m).choose m : ℚ) := by
        rw [Finset.sum_range_succ, Nat.choose_eq_zero_of_lt (by omega : m < m + 1),
          Nat.cast_zero, zero_pow (by norm_num), add_zero]
        exact_mod_cast vandermonde_sq m
      have hs2 : ∑ r ∈ Finset.range (m + 2),
          (if r = 0 then (0 : ℚ) else (m.choose (r - 1) : ℚ)) ^ 2 = ((2 * m).choose m : ℚ) := by
        rw [Finset.sum_range_succ']
        simp only [↓reduceIte, zero_pow (by norm_num : 2 ≠ 0), add_zero, Nat.succ_ne_zero,
          Nat.add_sub_cancel]
        exact_mod_cast vandermonde_sq m
      have hs3 : ∑ r ∈ Finset.range (m + 2),
          (m.choose r : ℚ) * (if r = 0 then (0 : ℚ) else (m.choose (r - 1) : ℚ)) =
          ((2 * m).choose (m - 1) : ℚ) := by
        rw [Finset.sum_range_succ']
        simp only [↓reduceIte, mul_zero, add_zero, Nat.succ_ne_zero, Nat.add_sub_cancel]
        rw [Finset.sum_range_succ, Nat.choose_eq_zero_of_lt (by omega : m < m + 1),
          Nat.cast_zero, zero_mul, add_zero]
        have hcomm : ∑ r ∈ Finset.range m, (m.choose (r + 1) : ℚ) * (m.choose r : ℚ) =
            ∑ r ∈ Finset.range m, (m.choose r : ℚ) * (m.choose (r + 1) : ℚ) :=
          Finset.sum_congr rfl fun r _ => mul_comm _ _
        rw [hcomm]
        exact_mod_cast vandermonde_shift m hm1
      rw [hs1, hs2, hs3]; ring
    have hcat : ((m : ℚ) + 1) * ((2 * m).choose (m - 1) : ℚ) =
        (m : ℚ) * ((2 * m).choose m : ℚ) := by
      have hnat : (m + 1) * (2 * m).choose (m - 1) = m * (2 * m).choose m := by
        have h := Nat.choose_succ_right_eq (2 * m) (m - 1)
        rw [Nat.sub_add_cancel hm1, show 2 * m - (m - 1) = m + 1 by omega] at h
        linarith
      exact_mod_cast hnat
    have h2n : 2 * (m + 1) - 2 = 2 * m := by omega
    simp only [Nat.add_sub_cancel, h2n]
    have hlhs : ∑ r ∈ Finset.Icc 0 (m / 2),
        ((((m + 1 : ℕ) : ℚ) - 2 * (r : ℚ)) * ((m + 1).choose r : ℚ) / ((m + 1 : ℕ) : ℚ)) ^ 2 =
        ∑ r ∈ Finset.Icc 0 (m / 2), c r ^ 2 := by
      refine Finset.sum_congr rfl fun r hr => ?_
      simp only [Finset.mem_Icc] at hr
      rw [Nat.cast_add, Nat.cast_one, hterm_eq r (by omega)]
    rw [hlhs]
    have hm_ne : ((m + 1 : ℕ) : ℚ) ≠ 0 := by positivity
    rw [eq_div_iff hm_ne, Nat.cast_add, Nat.cast_one]
    linear_combination ((m : ℚ) + 1) / 2 * (hfull_eval - hfull_eq_double) - hcat
