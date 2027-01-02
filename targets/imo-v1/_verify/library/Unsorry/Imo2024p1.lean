import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Data.Real.Archimedean
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-- The solutions are exactly the even integers. -/
def Imo2024p1.answer : Set ℝ := {x | ∃ k : ℤ, x = 2 * (k : ℝ)}

export Imo2024p1 (answer)

-- The affine sequence i ↦ 2ki + c satisfies all the divisibility conditions.
private theorem sum_model (k c : ℤ) (n : ℕ) :
    (∑ i ∈ Finset.Icc 1 n, ((i : ℤ) * (2 * k) + c)) = n * (((n : ℤ) + 1) * k + c) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_Icc_succ_top (Nat.succ_pos n), ih]
    push_cast
    ring

-- A first nonzero error would have to be a nonzero multiple of its own index.
private theorem zero_errors (g : ℕ → ℤ)
    (hd : ∀ n : ℕ, 0 < n → (n : ℤ) ∣ ∑ i ∈ Finset.Icc 1 n, g i)
    (hb : ∀ n : ℕ, 0 < n → -(n : ℤ) < g n ∧ g n < n) :
    ∀ n : ℕ, 0 < n → g n = 0 := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    obtain _ | m := n
    · omega
    have hsum : ∑ i ∈ Finset.Icc 1 m, g i = 0 := by
      apply Finset.sum_eq_zero
      intro i hi
      obtain ⟨h1, h2⟩ := Finset.mem_Icc.mp hi
      exact ih i (Nat.lt_succ_of_le h2) h1
    have h := hd _ hn
    rw [Finset.sum_Icc_succ_top (Nat.succ_pos m), hsum, zero_add] at h
    have := hb _ hn
    exact Int.eq_zero_of_dvd_of_natAbs_lt_natAbs h (by omega)

theorem imo2024p1 : {α : ℝ | ∀ n : ℕ, 0 < n → (n : ℤ) ∣ ∑ i ∈ Finset.Icc 1 n, ⌊i * α⌋} = answer := by
  ext α
  constructor
  · intro h
    -- Subtract the nearest even integer, leaving β in [-1, 1).
    let k := ⌊(α + 1) / 2⌋
    let β := α - 2 * (k : ℝ)
    have hlo : -1 ≤ β := by
      dsimp [β, k]
      linarith [Int.floor_le ((α + 1) / 2)]
    have hhi : β < 1 := by
      dsimp [β, k]
      linarith [Int.lt_floor_add_one ((α + 1) / 2)]
    let c : ℤ := if β < 0 then -1 else 0
    let g (i : ℕ) : ℤ := ⌊(i : ℝ) * β⌋ - c
    have hd : ∀ n : ℕ, 0 < n → (n : ℤ) ∣ ∑ i ∈ Finset.Icc 1 n, g i := by
      intro n hn
      have he (i : ℕ) : g i = ⌊(i : ℝ) * α⌋ - ((i : ℤ) * (2 * k) + c) := by
        have hsplit : (i : ℝ) * α = i * β + ((i : ℤ) * (2 * k) : ℤ) := by
          dsimp [β]
          push_cast
          ring
        rw [hsplit, Int.floor_add_intCast]
        dsimp [g]
        omega
      simp_rw [he, Finset.sum_sub_distrib, sum_model]
      exact dvd_sub (h n hn) (dvd_mul_right _ _)
    have hb : ∀ n : ℕ, 0 < n → -(n : ℤ) < g n ∧ g n < n := by
      intro n hn
      have hn' : (0 : ℝ) < n := by exact_mod_cast hn
      dsimp [g, c]
      split
      next hneg =>
        have h1 : -(n : ℤ) ≤ ⌊(n : ℝ) * β⌋ := by
          apply Int.le_floor.mpr
          push_cast
          linarith [mul_le_mul_of_nonneg_left hlo hn'.le]
        have h2 : ⌊(n : ℝ) * β⌋ < 0 := by
          rw [Int.floor_lt, Int.cast_zero]
          exact mul_neg_of_pos_of_neg hn' hneg
        omega
      next hpos =>
        have h1 := Int.floor_nonneg.mpr (mul_nonneg hn'.le (le_of_not_gt hpos))
        have h2 : ⌊(n : ℝ) * β⌋ < (n : ℤ) := by
          rw [Int.floor_lt, Int.cast_natCast]
          exact mul_lt_of_lt_one_right hn' hhi
        omega
    refine ⟨k, ?_⟩
    apply sub_eq_zero.mp
    change β = 0
    by_contra hne
    have hpos := abs_pos.mpr hne
    obtain ⟨n, hn⟩ := exists_nat_gt (1 / |β|)
    have hn' : (0 : ℝ) < n := (div_pos zero_lt_one hpos).trans hn
    have he : ⌊(n : ℝ) * β⌋ = c := sub_eq_zero.mp (zero_errors g hd hb n (by exact_mod_cast hn'))
    have ⟨l, u⟩ := Int.floor_eq_iff.mp he
    have hbig := (div_lt_iff₀ hpos).mp hn
    by_cases hneg : β < 0
    · rw [abs_of_neg hneg] at hbig
      simp only [c, if_pos hneg, Int.cast_neg, Int.cast_one] at l
      linarith
    · rw [abs_of_nonneg (le_of_not_gt hneg)] at hbig
      simp only [c, if_neg hneg, Int.cast_zero] at u
      linarith
  · rintro ⟨k, rfl⟩ n _
    have he (i : ℕ) : ⌊(i : ℝ) * (2 * (k : ℝ))⌋ = (i : ℤ) * (2 * k) + 0 := by
      simpa using (Int.floor_intCast (R := ℝ) ((i : ℤ) * (2 * k)))
    simp_rw [he, sum_model]
    exact dvd_mul_right _ _
