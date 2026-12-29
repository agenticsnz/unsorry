import Mathlib

open Nat Real

theorem putnam_1983_b4 (f : ℕ → ℤ)
    (a : ℕ → ℕ)
    (hf : f = fun (n : ℕ) ↦ n + Int.floor (√n))
    (ha0 : a 0 > 0)
    (han : ∀ n : ℕ, a (n + 1) = f (a n)) :
    (∃ i : ℕ, ∃ s : ℤ, a i = s ^ 2) := by
  have step (i : ℕ) (s : ℤ) (hs : 0 ≤ s) (hl : s ^ 2 ≤ (a i : ℤ))
      (hu : (a i : ℤ) < (s + 1) ^ 2) : (a (i + 1) : ℤ) = a i + s := by
    rw [han, hf]
    apply congrArg (fun v : ℤ => (a i : ℤ) + v)
    refine Int.floor_eq_iff.mpr ⟨?_, ?_⟩
    · apply (Real.le_sqrt (by positivity) (by positivity)).mpr
      exact_mod_cast hl
    · apply (Real.sqrt_lt (by positivity) (by positivity)).mpr
      exact_mod_cast hu
  have reach (d : ℕ) (i : ℕ) (s : ℤ) (hs : 0 ≤ s)
      (he : (a i : ℤ) = s ^ 2 + d) (hd : (d : ℤ) ≤ 2 * s) :
      ∃ j : ℕ, ∃ t : ℤ, (a j : ℤ) = t ^ 2 := by
    induction d using Nat.strongRecOn generalizing i s with
    | ind d ih =>
      by_cases hz : d = 0
      · exact ⟨i, s, by simpa [hz] using he⟩
      have h₁ := step i s hs (by omega) (by nlinarith)
      by_cases h : (d : ℤ) ≤ s
      · have h₂ := step (i + 1) s hs (by omega) (by nlinarith)
        have ht : ((d - 1 : ℕ) : ℤ) = d - (1 : ℤ) := by omega
        exact ih (d - 1) (by omega) (i + 2) (s + 1) (by omega) (by nlinarith) (by omega)
      · let t := ((d : ℤ) - s - 1).toNat
        have ht : (t : ℤ) = d - s - 1 := Int.toNat_of_nonneg (by omega)
        exact ih t (by omega) (i + 1) (s + 1) (by omega) (by nlinarith) (by omega)
  let s := Int.floor (Real.sqrt (a 0))
  have hs₁ : 1 ≤ s := by
    apply Int.le_floor.mpr
    rw [Int.cast_one]
    apply (Real.le_sqrt (by norm_num) (by positivity)).mpr
    rw [one_pow]
    exact_mod_cast (show 1 ≤ a 0 from ha0)
  have hs : 0 ≤ s := by omega
  have hl : s ^ 2 ≤ (a 0 : ℤ) := by
    have h : (s : ℝ) ^ 2 ≤ (a 0 : ℝ) :=
      (Real.le_sqrt (by positivity) (by positivity)).mp (Int.floor_le _)
    exact_mod_cast h
  have hu : (a 0 : ℤ) < (s + 1) ^ 2 := by
    have h : (a 0 : ℝ) < ((s : ℝ) + 1) ^ 2 :=
      (Real.sqrt_lt (by positivity) (by positivity)).mp (Int.lt_floor_add_one _)
    exact_mod_cast h
  let d := ((a 0 : ℤ) - s ^ 2).toNat
  have hd : (d : ℤ) = (a 0 : ℤ) - s ^ 2 := Int.toNat_of_nonneg (by omega)
  exact reach d 0 s hs (by omega) (by nlinarith)
