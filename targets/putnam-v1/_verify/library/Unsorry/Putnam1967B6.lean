import Mathlib

open Nat Topology Filter

theorem putnam_1967_b6 (f : ℝ → ℝ → ℝ)
(fdiff : (∀ y : ℝ, Differentiable ℝ (fun x : ℝ => f x y)) ∧ (∀ x : ℝ, Differentiable ℝ (fun y : ℝ => f x y)))
(fcont : ContinuousOn (fun p : ℝ × ℝ => f p.1 p.2) {p : ℝ × ℝ | p.1 ^ 2 + p.2 ^ 2 ≤ 1})
(fbound : ∀ x y : ℝ, (x ^ 2 + y ^ 2 ≤ 1) → |f x y| ≤ 1)
: ∃ x0 y0 : ℝ, (x0 ^ 2 + y0 ^ 2 < 1) ∧ ((deriv (fun x : ℝ => f x y0) x0) ^ 2 + (deriv (fun y : ℝ => f x0 y) y0) ^ 2 ≤ 16) := by
  let D := {p : ℝ × ℝ | p.1 ^ 2 + p.2 ^ 2 ≤ 1}
  let g := fun p : ℝ × ℝ => f p.1 p.2 - 2 * (p.1 ^ 2 + p.2 ^ 2)
  have hD : IsCompact D := by
    apply ((isCompact_Icc (α := ℝ) (a := -1) (b := 1)).prod
      (isCompact_Icc (α := ℝ) (a := -1) (b := 1))).of_isClosed_subset
    · exact isClosed_le (by fun_prop) continuous_const
    · intro p hp
      change p.1 ^ 2 + p.2 ^ 2 ≤ 1 at hp
      change (-1 ≤ p.1 ∧ p.1 ≤ 1) ∧ (-1 ≤ p.2 ∧ p.2 ≤ 1)
      constructor <;> constructor <;> nlinarith [sq_nonneg p.1, sq_nonneg p.2]
  have h0 : ((0, 0) : ℝ × ℝ) ∈ D := by norm_num [D]
  have hg : ContinuousOn g D := fcont.sub (by fun_prop)
  obtain ⟨p, hp, hmax⟩ := hD.exists_isMaxOn ⟨_, h0⟩ hg
  have hchoose : ∃ q : ℝ × ℝ, q.1 ^ 2 + q.2 ^ 2 < 1 ∧ IsMaxOn g D q := by
    by_cases hi : p.1 ^ 2 + p.2 ^ 2 < 1
    · exact ⟨p, hi, hmax⟩
    · have hp' : p.1 ^ 2 + p.2 ^ 2 = 1 := le_antisymm hp (le_of_not_gt hi)
      have hf0 := (abs_le.mp (fbound 0 0 h0)).1
      have hfp := (abs_le.mp (fbound p.1 p.2 hp)).2
      have hle : g p ≤ g (0, 0) := by
        dsimp [g]
        rw [hp']
        linarith
      exact ⟨(0, 0), by norm_num, fun z hz => (isMaxOn_iff.mp hmax z hz).trans hle⟩
  obtain ⟨⟨x, y⟩, hi, hmax⟩ := hchoose
  change x ^ 2 + y ^ 2 < 1 at hi
  have hx : IsLocalMax (fun t => g (t, y)) x := by
    have hcont : Continuous (fun t : ℝ => t ^ 2 + y ^ 2) := by fun_prop
    filter_upwards [hcont.continuousAt.tendsto.eventually_lt_const hi] with t ht
    exact isMaxOn_iff.mp hmax (t, y) (show (t, y) ∈ D from le_of_lt ht)
  have hy : IsLocalMax (fun t => g (x, t)) y := by
    have hcont : Continuous (fun t : ℝ => x ^ 2 + t ^ 2) := by fun_prop
    filter_upwards [hcont.continuousAt.tendsto.eventually_lt_const hi] with t ht
    exact isMaxOn_iff.mp hmax (x, t) (show (x, t) ∈ D from le_of_lt ht)
  have dx := (fdiff.1 y x).hasDerivAt.sub
    ((((hasDerivAt_id x).pow 2).add_const (y ^ 2)).const_mul 2)
  have dy := (fdiff.2 x y).hasDerivAt.sub
    ((((hasDerivAt_id y).pow 2).const_add (x ^ 2)).const_mul 2)
  have hdx : deriv (fun t => f t y) x = 4 * x := by
    have H := hx.hasDerivAt_eq_zero dx
    dsimp at H
    linarith
  have hdy : deriv (fun t => f x t) y = 4 * y := by
    have H := hy.hasDerivAt_eq_zero dy
    dsimp at H
    linarith
  exact ⟨x, y, hi, by rw [hdx, hdy]; nlinarith⟩
