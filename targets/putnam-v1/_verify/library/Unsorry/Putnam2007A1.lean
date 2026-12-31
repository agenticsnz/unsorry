import Mathlib

abbrev putnam_2007_a1_solution : Set ℝ := {2 / 3, 3 / 2, (13 + √601) / 12, (13 - √601) / 12}

theorem putnam_2007_a1 (P : (ℝ → ℝ) → Prop)
    (P_def : ∀ f, P f ↔ ∃ x y, f x = y ∧ f y = x ∧ deriv f x * deriv f y = 1)
    (α : ℝ) :
    P (fun t ↦ α * t ^ 2 + α * t + 1 / 24) ↔ α ∈ putnam_2007_a1_solution := by
  let f : ℝ → ℝ := fun t ↦ α * t ^ 2 + α * t + 1 / 24
  let g : ℝ → ℝ := fun t ↦ α * (2 * t + 1)
  let D := (α - 1) ^ 2 - α / 6
  have hg (t : ℝ) : deriv f t = g t := by
    have h := ((((hasDerivAt_id' t).pow 2).const_mul α).add
      ((hasDerivAt_id' t).const_mul α)).add_const (1 / 24)
    rw [show deriv f t = _ from h.deriv]
    norm_num [g]
    ring
  have disc (t : ℝ) : (g t - 1) ^ 2 = D + 4 * α * (f t - t) := by
    dsimp [D, f, g]
    ring
  have hs : (√601 : ℝ) ^ 2 = 601 := Real.sq_sqrt (by norm_num)
  change P f ↔ _
  rw [P_def]
  simp only [putnam_2007_a1_solution, Set.mem_insert_iff, Set.mem_singleton_iff, hg]
  constructor
  · rintro ⟨x, y, hx, hy, h⟩
    -- A genuine two-cycle would force both derivatives to be -1.
    have hxy : x = y := by
      by_contra hne
      have hp : (x - y) * (α * (x + y + 1) + 1) = 0 := by
        dsimp [f] at hx hy
        linear_combination hx - hy
      have hz := (mul_eq_zero.mp hp).resolve_left (sub_ne_zero.mpr hne)
      have hsum : g x + g y = -2 := by
        dsimp [g]
        linear_combination 2 * hz
      have heq : g x = g y := by
        have : (g x - g y) ^ 2 = 0 := by
          linear_combination (g x + g y - 2) * hsum - 4 * h
        exact sub_eq_zero.mp (sq_eq_zero_iff.mp this)
      have hzero : α * (x - y) = 0 := by
        dsimp [g] at heq
        linear_combination heq / 2
      have ha := (mul_eq_zero.mp hzero).resolve_right (sub_ne_zero.mpr hne)
      simp [ha] at hz
    rw [← hxy] at h hx
    have hd := disc x
    rw [hx, sub_self, mul_zero, add_zero] at hd
    rcases sq_eq_one_iff.mp (show g x ^ 2 = 1 by rw [sq, h]) with h₁ | h₁
    · rw [h₁] at hd
      have he : (α - 2 / 3) * (α - 3 / 2) = 0 := by
        dsimp [D] at hd
        linarith
      rcases mul_eq_zero.mp he with hz | hz
      · exact Or.inl (sub_eq_zero.mp hz)
      · exact Or.inr (Or.inl (sub_eq_zero.mp hz))
    · rw [h₁] at hd
      have he : (α - (13 + √601) / 12) * (α - (13 - √601) / 12) = 0 := by
        dsimp [D] at hd
        linarith only [hs, hd]
      exact Or.inr (Or.inr ((mul_eq_zero.mp he).imp sub_eq_zero.mp sub_eq_zero.mp))
  · intro hα
    -- Choose a fixed point with the required derivative.
    obtain ⟨k, hk, hd⟩ : ∃ k : ℝ, k * k = 1 ∧ (k - 1) ^ 2 = D := by
      rcases hα with h | h | h | h
      · exact ⟨1, by norm_num, by dsimp [D]; rw [h]; norm_num⟩
      · exact ⟨1, by norm_num, by dsimp [D]; rw [h]; norm_num⟩
      · exact ⟨-1, by norm_num, by dsimp [D]; rw [h]; linarith only [hs]⟩
      · exact ⟨-1, by norm_num, by dsimp [D]; rw [h]; linarith only [hs]⟩
    have hne : α ≠ 0 := by
      intro hz
      dsimp [D] at hd
      rw [hz] at hd
      have hhalf : k = 1 / 2 := by nlinarith
      rw [hhalf] at hk
      norm_num at hk
    let x := (k - α) / (2 * α)
    have hx : g x = k := by
      dsimp [g, x]
      field_simp
      ring
    have hfix : f x = x := by
      have he := disc x
      rw [hx, hd] at he
      exact sub_eq_zero.mp ((mul_eq_zero.mp (show 4 * α * (f x - x) = 0 by linarith only [he])).resolve_left
        (mul_ne_zero (by norm_num) hne))
    exact ⟨x, x, hfix, hfix, by rw [hx, hk]⟩
