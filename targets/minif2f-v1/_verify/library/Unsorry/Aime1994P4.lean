import Mathlib

/-!
Goal `aime-1994-p4` (AIME 1994, Problem 4):
The unique positive integer `n` with `∑ k ∈ Finset.Icc 1 n, ⌊log₂ k⌋ = 1994` is `n = 312`.
Grouping by dyadic intervals `[2^j, 2^(j+1) - 1]` gives `1538` on `[1, 255]`,
and `57` further terms of value `8` on `[256, 312]` bring the total to `1994`.
Strict monotonicity for `n ≥ 1` forces `n = 312`.
-/

private lemma floor_logb_two_eq {j k : ℕ} (h1 : 2 ^ j ≤ k) (h2 : k < 2 ^ (j + 1)) :
    Int.floor (Real.logb 2 (k : ℝ)) = (j : ℤ) := by
  have hk_pos : (0 : ℝ) < (k : ℝ) := by
    have : 0 < 2 ^ j := by positivity
    exact_mod_cast lt_of_lt_of_le this h1
  rw [Int.floor_eq_iff]
  constructor
  · rw [show ((j : ℤ) : ℝ) = (j : ℝ) by norm_cast]
    rw [Real.le_logb_iff_rpow_le (by norm_num : (1 : ℝ) < 2) hk_pos, Real.rpow_natCast]
    exact_mod_cast h1
  · rw [show ((j : ℤ) : ℝ) + 1 = ((j + 1 : ℕ) : ℝ) by push_cast; ring]
    rw [Real.logb_lt_iff_lt_rpow (by norm_num : (1 : ℝ) < 2) hk_pos, Real.rpow_natCast]
    exact_mod_cast h2

private lemma sum_Icc_floor_logb_two_const {a b j : ℕ}
    (h1 : 2 ^ j ≤ a) (h2 : b < 2 ^ (j + 1)) :
    (∑ k ∈ Finset.Icc a b, Int.floor (Real.logb 2 (k : ℝ))) =
      ((b + 1 - a : ℕ) : ℤ) * (j : ℤ) := by
  have hcongr : ∀ k ∈ Finset.Icc a b, Int.floor (Real.logb 2 (k : ℝ)) = (j : ℤ) := by
    intro k hk
    simp only [Finset.mem_Icc] at hk
    exact floor_logb_two_eq (le_trans h1 hk.1) (lt_of_le_of_lt hk.2 h2)
  rw [Finset.sum_congr rfl hcongr, Finset.sum_const, Nat.card_Icc, nsmul_eq_mul]

private lemma sum_Icc_split (f : ℕ → ℤ) {a m b : ℕ} (ham : a ≤ m) (hmb : m < b) :
    (∑ k ∈ Finset.Icc a b, f k) =
      (∑ k ∈ Finset.Icc a m, f k) + (∑ k ∈ Finset.Icc (m + 1) b, f k) := by
  have hu : Finset.Icc a b = Finset.Icc a m ∪ Finset.Icc (m + 1) b := by
    ext k; simp only [Finset.mem_union, Finset.mem_Icc]; omega
  have hd : Disjoint (Finset.Icc a m) (Finset.Icc (m + 1) b) := by
    rw [Finset.disjoint_left]; intro k h1 h2
    simp only [Finset.mem_Icc] at h1 h2; omega
  rw [hu, Finset.sum_union hd]

private lemma floor_logb_two_pos {k : ℕ} (hk : 2 ≤ k) :
    (1 : ℤ) ≤ Int.floor (Real.logb 2 (k : ℝ)) := by
  apply Int.le_floor.mpr
  have hk_pos : (0 : ℝ) < (k : ℝ) := by exact_mod_cast (by omega : 0 < k)
  push_cast
  rw [Real.le_logb_iff_rpow_le (by norm_num : (1 : ℝ) < 2) hk_pos, Real.rpow_one]
  exact_mod_cast hk

theorem aime_1994_p4 (n : ℕ) (_h₀ : 0 < n)
    (h₀ : (∑ k ∈ Finset.Icc 1 n, Int.floor (Real.logb 2 k)) = 1994) : n = 312 := by
  let f : ℕ → ℤ := fun k => Int.floor (Real.logb 2 (k : ℝ))
  have h312 : (∑ k ∈ Finset.Icc 1 312, f k) = 1994 := by
    rw [sum_Icc_split f (by omega : 1 ≤ 255) (by omega : 255 < 312)]
    rw [sum_Icc_split f (by omega : 1 ≤ 127) (by omega : 127 < 255)]
    rw [sum_Icc_split f (by omega : 1 ≤ 63) (by omega : 63 < 127)]
    rw [sum_Icc_split f (by omega : 1 ≤ 31) (by omega : 31 < 63)]
    rw [sum_Icc_split f (by omega : 1 ≤ 15) (by omega : 15 < 31)]
    rw [sum_Icc_split f (by omega : 1 ≤ 7) (by omega : 7 < 15)]
    rw [sum_Icc_split f (by omega : 1 ≤ 3) (by omega : 3 < 7)]
    rw [sum_Icc_split f (by omega : 1 ≤ 1) (by omega : 1 < 3)]
    have b0 := sum_Icc_floor_logb_two_const (a := 1) (b := 1) (j := 0) (by norm_num) (by norm_num)
    have b1 := sum_Icc_floor_logb_two_const (a := 2) (b := 3) (j := 1) (by norm_num) (by norm_num)
    have b2 := sum_Icc_floor_logb_two_const (a := 4) (b := 7) (j := 2) (by norm_num) (by norm_num)
    have b3 := sum_Icc_floor_logb_two_const (a := 8) (b := 15) (j := 3) (by norm_num) (by norm_num)
    have b4 := sum_Icc_floor_logb_two_const (a := 16) (b := 31) (j := 4) (by norm_num) (by norm_num)
    have b5 := sum_Icc_floor_logb_two_const (a := 32) (b := 63) (j := 5) (by norm_num) (by norm_num)
    have b6 := sum_Icc_floor_logb_two_const (a := 64) (b := 127) (j := 6) (by norm_num) (by norm_num)
    have b7 := sum_Icc_floor_logb_two_const (a := 128) (b := 255) (j := 7) (by norm_num) (by norm_num)
    have b8 := sum_Icc_floor_logb_two_const (a := 256) (b := 312) (j := 8) (by norm_num) (by norm_num)
    dsimp only [f]
    rw [b0, b1, b2, b3, b4, b5, b6, b7, b8]
    norm_num
  have hmono : ∀ a b, 1 ≤ a → a < b →
      (∑ k ∈ Finset.Icc 1 a, f k) < (∑ k ∈ Finset.Icc 1 b, f k) := by
    intro a b ha hab
    rw [sum_Icc_split f ha hab]
    have hpos : (0 : ℤ) < ∑ k ∈ Finset.Icc (a + 1) b, f k := by
      have hle : ∑ k ∈ Finset.Icc (a + 1) b, (1 : ℤ) ≤ ∑ k ∈ Finset.Icc (a + 1) b, f k :=
        Finset.sum_le_sum fun k hk => floor_logb_two_pos (by simp only [Finset.mem_Icc] at hk; omega)
      simp only [Finset.sum_const, Nat.card_Icc, nsmul_eq_mul, mul_one] at hle
      omega
    omega
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hgt
  · have := hmono n 312 _h₀ hlt
    change (∑ k ∈ Finset.Icc 1 n, f k) = 1994 at h₀
    omega
  · have := hmono 312 n (by omega) hgt
    change (∑ k ∈ Finset.Icc 1 n, f k) = 1994 at h₀
    omega
