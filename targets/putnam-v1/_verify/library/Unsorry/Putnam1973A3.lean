import Mathlib

open Nat Set MeasureTheory Topology Filter

theorem putnam_1973_a3 (b : ℤ → ℝ)
(hb : b = fun (n : ℤ) => sInf {k + (n : ℝ)/(k : ℝ) | k > (0 : ℤ)})
: ∀ n : ℤ, n > 0 → floor (b n) = floor (Real.sqrt (4 * n + 1)) := by
  intro n hn
  let m := Nat.floor (Real.sqrt (4 * (n : ℝ) + 1))
  have hpos : 0 ≤ 4 * (n : ℝ) + 1 := by positivity
  have hm : 1 ≤ m := by
    apply (Nat.one_le_floor_iff _).mpr
    apply (Real.le_sqrt (by norm_num) hpos).mpr
    have : 0 < (n : ℝ) := by exact_mod_cast hn
    linarith
  have hlo : (m : ℤ) ^ 2 ≤ 4 * n + 1 := by
    have h : (m : ℝ) ^ 2 ≤ 4 * (n : ℝ) + 1 :=
      (Real.le_sqrt (by positivity) hpos).mp (Nat.floor_le (Real.sqrt_nonneg _))
    exact_mod_cast h
  have hhi : 4 * n + 1 < ((m : ℤ) + 1) ^ 2 := by
    have h : 4 * (n : ℝ) + 1 < ((m : ℝ) + 1) ^ 2 :=
      (Real.sqrt_lt hpos (by positivity)).mp (Nat.lt_floor_add_one _)
    exact_mod_cast h
  let D := {k + (n : ℝ) / (k : ℝ) | k > (0 : ℤ)}
  have lower : ∀ y ∈ D, (m : ℝ) ≤ y := by
    rintro _ ⟨k, hk, rfl⟩
    have hprod : k * ((m : ℤ) - k) ≤ n := by
      have h : 4 * (k * ((m : ℤ) - k)) ≤ 4 * n + 1 := by
        nlinarith only [hlo, sq_nonneg ((m : ℤ) - 2 * k)]
      omega
    have h : (k : ℝ) * (m - (k : ℝ)) ≤ (n : ℝ) := by exact_mod_cast hprod
    have hk' : 0 < (k : ℝ) := by exact_mod_cast hk
    rw [← sub_le_iff_le_add', le_div_iff₀ hk', mul_comm]
    exact h
  let j := ((m : ℤ) + 1) / 2
  have hj : 0 < j := by dsimp [j]; omega
  have hmid : ((m : ℤ) + 1 - 2 * j) ^ 2 ≤ 1 := by
    have h : (m : ℤ) + 1 - 2 * j = 0 ∨ (m : ℤ) + 1 - 2 * j = 1 := by dsimp [j]; omega
    rcases h with h | h <;> rw [h] <;> norm_num
  have hprod : n < j * ((m : ℤ) + 1 - j) := by
    nlinarith only [hhi, hmid]
  have hmem : (j : ℝ) + (n : ℝ) / j ∈ D := ⟨j, hj, rfl⟩
  have hlow := le_csInf ⟨_, hmem⟩ lower
  rw [hb]
  change Nat.floor (sInf D) = m
  refine (Nat.floor_eq_iff ((Nat.cast_nonneg _).trans hlow)).mpr ⟨hlow, ?_⟩
  apply lt_of_le_of_lt (csInf_le ⟨_, lower⟩ hmem)
  have hj' : 0 < (j : ℝ) := by exact_mod_cast hj
  rw [← lt_sub_iff_add_lt', div_lt_iff₀ hj', mul_comm]
  exact_mod_cast hprod
