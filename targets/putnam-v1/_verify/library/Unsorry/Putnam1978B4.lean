import Mathlib

open Set Real Filter Topology Polynomial

private def orderedSolution (a b c d : ℤ) : Prop :=
  1 ≤ a ∧ a ≤ b ∧ b ≤ c ∧ c ≤ d ∧
  a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2 = a * b * c + a * b * d + a * c * d + b * c * d

private lemma nextSolution {a b c d : ℤ} (h : orderedSolution a b c d) :
    ∃ e, d < e ∧ orderedSolution b c d e := by
  obtain ⟨ha, hab, hbc, hcd, he⟩ := h
  have hb : 1 ≤ b := by omega
  have hc : 1 ≤ c := by omega
  have hd : 1 ≤ d := by omega
  have hgt : d < b * c + b * d + c * d - a := by
    nlinarith [mul_le_mul_of_nonneg_right hb (by omega : 0 ≤ c),
      mul_le_mul_of_nonneg_right hb (by omega : 0 ≤ d),
      mul_le_mul_of_nonneg_right hc (by omega : 0 ≤ d)]
  refine ⟨_, hgt, hb, hbc, hcd, hgt.le, ?_⟩
  linear_combination he

private lemma largeSolution (k : ℕ) :
    ∃ a b c d : ℤ, (k : ℤ) ≤ a ∧ orderedSolution a b c d := by
  induction k with
  | zero => exact ⟨1, 1, 1, 1, by norm_num, by norm_num [orderedSolution]⟩
  | succ k ih =>
    obtain ⟨a, b, c, d, hk, h⟩ := ih
    obtain ⟨e, he, h₁⟩ := nextSolution h
    obtain ⟨f, _, h₂⟩ := nextSolution h₁
    obtain ⟨g, _, h₃⟩ := nextSolution h₂
    obtain ⟨t, _, h₄⟩ := nextSolution h₃
    obtain ⟨_, hab, hbc, hcd, _⟩ := h
    exact ⟨e, f, g, t, by omega, h₄⟩

theorem putnam_1978_b4 :
  ∀ N : ℝ,
    ∃ a b c d : ℤ,
      a > N ∧ b > N ∧ c > N ∧ d > N ∧
      a ^ 2 + b ^ 2 + c ^ 2 + d ^ 2 = a * b * c + a * b * d + a * c * d + b * c * d := by
  intro N
  obtain ⟨k, hk⟩ := exists_nat_gt N
  obtain ⟨a, b, c, d, hk', _, hab, hbc, hcd, he⟩ := largeSolution k
  have ha : N < a := hk.trans_le (by exact_mod_cast hk')
  have hb : N < b := ha.trans_le (by exact_mod_cast hab)
  have hc : N < c := hb.trans_le (by exact_mod_cast hbc)
  exact ⟨a, b, c, d, ha, hb, hc, hc.trans_le (by exact_mod_cast hcd), he⟩
