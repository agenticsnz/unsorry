import Mathlib

open BigOperators Real Nat Topology Rat

private lemma sumSquarePowers2019 (z : ℂ) (h : z ^ 4 = -1) :
    (∑ k ∈ Finset.Icc (1 : ℕ) 12, z ^ k ^ 2) = 6 * z := by
  have h8 : z ^ 8 = 1 := by
    rw [show (8 : ℕ) = 4 * 2 by decide, pow_mul, h]
    norm_num
  have hr (r : ℕ) : z ^ r = z ^ (r % 8) := by
    conv =>
      lhs
      rw [← Nat.mod_add_div r 8, pow_add, pow_mul, h8, one_pow, mul_one]
  have hs : (∑ k ∈ Finset.Icc (1 : ℕ) 12, z ^ k ^ 2) =
      ∑ k ∈ Finset.Icc (1 : ℕ) 12, z ^ (k ^ 2 % 8) :=
    Finset.sum_congr rfl (fun k _ => hr (k ^ 2))
  let f (k : ℕ) := z ^ (k ^ 2 % 8)
  have block (a : ℕ) : (∑ k ∈ Finset.Ico a (a + 4), f k) =
      f a + f (a + 1) + f (a + 2) + f (a + 3) := by
    rw [show a + 4 = a + 1 + 1 + 1 + 1 by omega,
      Finset.sum_Ico_succ_top (by omega), Finset.sum_Ico_succ_top (by omega),
      Finset.sum_Ico_succ_top (by omega), Nat.Ico_succ_singleton, Finset.sum_singleton]
  rw [hs, ← Finset.Ico_add_one_right_eq_Icc]
  change (∑ k ∈ Finset.Ico 1 13, f k) = 6 * z
  have h₁ := Finset.sum_Ico_consecutive f (show 1 ≤ 5 by decide) (show 5 ≤ 9 by decide)
  have h₂ := Finset.sum_Ico_consecutive f (show 1 ≤ 9 by decide) (show 9 ≤ 13 by decide)
  rw [← h₂, ← h₁]
  change (∑ k ∈ Finset.Ico 1 (1 + 4), f k) + (∑ k ∈ Finset.Ico 5 (5 + 4), f k) +
      (∑ k ∈ Finset.Ico 9 (9 + 4), f k) = 6 * z
  rw [block, block, block]
  norm_num [f, h]
  ring

theorem amc12a_2019_p21 (z : ℂ) (h₀ : z = (1 + Complex.I) / Real.sqrt 2) :
  ((∑ k ∈ Finset.Icc 1 12, z ^ k ^ 2) * (∑ k ∈ Finset.Icc 1 12, 1 / z ^ k ^ 2)) = 36 := by
  have hr : (↑(Real.sqrt 2) : ℂ) ^ 2 = 2 := by
    exact_mod_cast Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)
  have hz : z ^ 2 = Complex.I := by
    rw [h₀, div_pow, hr]
    linear_combination Complex.I_sq / 2
  have h4 : z ^ 4 = -1 := by
    rw [show (4 : ℕ) = 2 * 2 by decide, pow_mul, hz, Complex.I_sq]
  have hn : z ≠ 0 := by
    intro he
    rw [he] at h4
    norm_num at h4
  have hi : (z⁻¹) ^ 4 = -1 := by rw [inv_pow, h4]; norm_num
  rw [sumSquarePowers2019 z h4]
  simp only [one_div, ← inv_pow, sumSquarePowers2019 z⁻¹ hi]
  rw [mul_mul_mul_comm, mul_inv_cancel₀ hn]
  norm_num
