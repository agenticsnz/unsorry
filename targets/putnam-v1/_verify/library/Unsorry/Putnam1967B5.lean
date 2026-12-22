import Mathlib

open Nat Topology Filter

theorem putnam_1967_b5 (n : ℕ)
(hn : n > 0)
: (1 : ℚ)/2 = ∑ i ∈ Finset.range n, (Nat.choose (n + i - 1) i) * (2 : ℚ)^(-(n : ℤ) - i) := by
  let f : ℕ → ℚ := fun m =>
    ∑ i ∈ Finset.range m, (Nat.choose (m + i - 1) i : ℚ) * (2 : ℚ) ^ (-(m : ℤ) - i)
  suffices h : ∀ m ≥ 1, f m = 1 / 2 by exact (h n hn).symm
  intro m hm
  induction m, hm using Nat.le_induction with
  | base =>
    simp [f]
  | succ m hm ih =>
    have hstep : f (m + 1) = f m := by
      have hf1 : f (m + 1) =
          (2 : ℚ) ^ (-(m + 1 : ℤ)) +
          ∑ j ∈ Finset.range m,
            (Nat.choose (m + j + 1) (j + 1) : ℚ) * (2 : ℚ) ^ (-(m + 1 : ℤ) - (j + 1 : ℕ)) := by
        dsimp only [f]
        rw [Finset.sum_range_succ']
        simp only [Nat.add_zero, Nat.add_sub_cancel, Nat.choose_zero_right, Nat.cast_one,
          Nat.cast_zero, sub_zero, one_mul, Nat.cast_add]
        rw [add_comm]
        congr 1
        refine Finset.sum_congr rfl fun j _ => ?_
        have hidx : m + 1 + (j + 1) - 1 = m + j + 1 := by omega
        rw [hidx]
      have hpascal : ∀ j : ℕ,
          (Nat.choose (m + j + 1) (j + 1) : ℚ) =
            (Nat.choose (m + j) j : ℚ) + (Nat.choose (m + j) (j + 1) : ℚ) := by
        intro j
        exact_mod_cast Nat.choose_succ_succ (m + j) j
      simp_rw [hpascal, add_mul, Finset.sum_add_distrib] at hf1
      have hS1 : ∑ j ∈ Finset.range m,
          (Nat.choose (m + j) j : ℚ) * (2 : ℚ) ^ (-(m + 1 : ℤ) - (j + 1 : ℕ)) =
          (1 / 2 : ℚ) * (f (m + 1) - (Nat.choose (2 * m) m : ℚ) * (2 : ℚ) ^ (-(2 * (m : ℤ) + 1))) := by
        have hsplit : f (m + 1) =
            (∑ j ∈ Finset.range m,
              (Nat.choose (m + j) j : ℚ) * (2 : ℚ) ^ (-(m + 1 : ℤ) - j)) +
            (Nat.choose (2 * m) m : ℚ) * (2 : ℚ) ^ (-(2 * (m : ℤ) + 1)) := by
          dsimp only [f]
          rw [Finset.sum_range_succ]
          congr 1
          · refine Finset.sum_congr rfl fun j _ => ?_
            have h1 : m + 1 + j - 1 = m + j := by omega
            rw [h1, Nat.cast_add, Nat.cast_one]
          · have h1 : m + 1 + m - 1 = 2 * m := by omega
            have h2 : -((m + 1 : ℕ) : ℤ) - (m : ℤ) = -(2 * (m : ℤ) + 1) := by omega
            rw [h1, h2]
        rw [hsplit, add_sub_cancel_right, Finset.mul_sum]
        refine Finset.sum_congr rfl fun j _ => ?_
        have hexp : (2 : ℚ) ^ (-(m + 1 : ℤ) - (j + 1 : ℕ)) =
            (1 / 2 : ℚ) * (2 : ℚ) ^ (-(m + 1 : ℤ) - j) := by
          have he : -(m + 1 : ℤ) - ((j + 1 : ℕ) : ℤ) = -1 + (-(m + 1 : ℤ) - (j : ℤ)) := by omega
          rw [he, zpow_add₀ (by norm_num : (2 : ℚ) ≠ 0)]
          norm_num
        rw [hexp]; ring
      have hS2 : (2 : ℚ) ^ (-(m + 1 : ℤ)) +
          ∑ j ∈ Finset.range m,
            (Nat.choose (m + j) (j + 1) : ℚ) * (2 : ℚ) ^ (-(m + 1 : ℤ) - (j + 1 : ℕ)) =
          (1 / 2 : ℚ) * f m +
            (Nat.choose (2 * m - 1) m : ℚ) * (2 : ℚ) ^ (-(2 * (m : ℤ) + 1)) := by
        have hsplit : ∑ i ∈ Finset.range (m + 1),
            (Nat.choose (m + i - 1) i : ℚ) * (2 : ℚ) ^ (-(m : ℤ) - i) =
            f m + (Nat.choose (2 * m - 1) m : ℚ) * (2 : ℚ) ^ (-(2 * (m : ℤ))) := by
          rw [Finset.sum_range_succ]
          congr 1
          have h1 : m + m - 1 = 2 * m - 1 := by omega
          have h2 : -(m : ℤ) - (m : ℤ) = -(2 * (m : ℤ)) := by omega
          rw [h1, h2]
        have hshift : ∑ i ∈ Finset.range (m + 1),
            (Nat.choose (m + i - 1) i : ℚ) * (2 : ℚ) ^ (-(m : ℤ) - i) =
            (2 : ℚ) ^ (-(m : ℤ)) +
            ∑ j ∈ Finset.range m,
              (Nat.choose (m + j) (j + 1) : ℚ) * (2 : ℚ) ^ (-(m : ℤ) - (j + 1 : ℕ)) := by
          rw [Finset.sum_range_succ']
          simp only [Nat.add_zero, Nat.choose_zero_right, Nat.cast_one, Nat.cast_zero,
            sub_zero, one_mul]
          rw [add_comm]
          congr 1
        have hmul : (1 / 2 : ℚ) * ((2 : ℚ) ^ (-(m : ℤ)) +
            ∑ j ∈ Finset.range m,
              (Nat.choose (m + j) (j + 1) : ℚ) * (2 : ℚ) ^ (-(m : ℤ) - (j + 1 : ℕ))) =
            (2 : ℚ) ^ (-(m + 1 : ℤ)) +
            ∑ j ∈ Finset.range m,
              (Nat.choose (m + j) (j + 1) : ℚ) * (2 : ℚ) ^ (-(m + 1 : ℤ) - (j + 1 : ℕ)) := by
          rw [mul_add, Finset.mul_sum]
          congr 1
          · have he : -(m + 1 : ℤ) = -1 + -(m : ℤ) := by omega
            rw [he, zpow_add₀ (by norm_num : (2 : ℚ) ≠ 0)]; norm_num
          · refine Finset.sum_congr rfl fun j _ => ?_
            have he : -(m + 1 : ℤ) - ((j + 1 : ℕ) : ℤ) = -1 + (-(m : ℤ) - ((j + 1 : ℕ) : ℤ)) := by
              omega
            rw [he, zpow_add₀ (by norm_num : (2 : ℚ) ≠ 0)]; norm_num; ring
        have hlast : (1 / 2 : ℚ) * (2 : ℚ) ^ (-(2 * (m : ℤ))) =
            (2 : ℚ) ^ (-(2 * (m : ℤ) + 1)) := by
          have he : -(2 * (m : ℤ) + 1) = -1 + -(2 * (m : ℤ)) := by omega
          rw [he, zpow_add₀ (by norm_num : (2 : ℚ) ≠ 0)]; norm_num
        rw [← hmul, ← hshift, hsplit]
        linear_combination (Nat.choose (2 * m - 1) m : ℚ) * hlast
      have hcentral : (Nat.choose (2 * m) m : ℚ) = 2 * (Nat.choose (2 * m - 1) m : ℚ) := by
        have hnat : Nat.choose (2 * m) m = 2 * Nat.choose (2 * m - 1) m := by
          obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : m ≠ 0)
          have hsub : 2 * (k + 1) - 1 = 2 * k + 1 := by omega
          have h2 : 2 * (k + 1) = (2 * k + 1) + 1 := by omega
          rw [Nat.succ_eq_add_one, hsub, h2, Nat.choose_succ_succ]
          have hsym : Nat.choose (2 * k + 1) k = Nat.choose (2 * k + 1) (k + 1) := by
            have := Nat.choose_symm (show k ≤ 2 * k + 1 by omega)
            have hs : 2 * k + 1 - k = k + 1 := by omega
            rw [hs] at this
            exact this.symm
          rw [Nat.succ_eq_add_one]
          omega
        exact_mod_cast hnat
      rw [hcentral] at hS1
      linarith [hf1, hS1, hS2]
    rw [hstep, ih]
