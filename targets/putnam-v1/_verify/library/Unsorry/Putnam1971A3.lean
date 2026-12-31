import Mathlib

open Set

private lemma chord_identity (x y z w u v : ℝ)
    (hx : x^2 + y^2 = 2 * (u*x + v*y)) (hz : z^2 + w^2 = 2 * (u*z + v*w)) :
    (x^2 + y^2) * (z^2 + w^2) * ((z-x)^2 + (w-y)^2) =
      4 * (u^2 + v^2) * (x*w-y*z)^2 := by
  calc
    _ = (z^2 + w^2) * (2 * (u*x + v*y))^2 +
        (x^2 + y^2) * (2 * (u*z + v*w))^2 -
        2 * (x*z + y*w) * (2 * (u*x + v*y)) * (2 * (u*z + v*w)) := by
      rw [← hx, ← hz]
      ring
    _ = _ := by ring

private lemma chord_sq_pos {p q : ℝ × ℝ} (hne : p ≠ q) :
    0 < (p.1 - q.1)^2 + (p.2 - q.2)^2 := by
  by_cases hx : p.1 = q.1
  · have hy : p.2 ≠ q.2 := fun he => hne (Prod.ext hx he)
    exact add_pos_of_nonneg_of_pos (sq_nonneg _) (sq_pos_of_ne_zero (sub_ne_zero.mpr hy))
  exact add_pos_of_pos_of_nonneg (sq_pos_of_ne_zero (sub_ne_zero.mpr hx)) (sq_nonneg _)

theorem putnam_1971_a3 (a b c : ℝ × ℝ)
    (R : ℝ)
    (habclattice : a.1 = round a.1 ∧ a.2 = round a.2 ∧ b.1 = round b.1 ∧ b.2 = round b.2 ∧ c.1 = round c.1 ∧ c.2 = round c.2)
    (habcneq : a ≠ b ∧ a ≠ c ∧ b ≠ c)
    (hR : R > 0)
    (hcircle : ∃ C : ℝ × ℝ,
      √((a.1 - C.1)^2 + (a.2 - C.2)^2) = R ∧
      √((b.1 - C.1)^2 + (b.2 - C.2)^2) = R ∧
      √((c.1 - C.1)^2 + (c.2 - C.2)^2) = R) :
    (√((a.1 - b.1)^2 + (a.2 - b.2)^2)) * (√((a.1 - c.1)^2 + (a.2 - c.2)^2)) * (√((b.1 - c.1)^2 + (b.2 - c.2)^2)) ≥ 2 * R := by
  obtain ⟨o, ha, hb, hc⟩ := hcircle
  have rad (p : ℝ × ℝ) (h : √((p.1-o.1)^2 + (p.2-o.2)^2) = R) :
      (p.1-o.1)^2 + (p.2-o.2)^2 = R^2 := by
    rw [← h, Real.sq_sqrt (by positivity)]
  have ra := rad a ha
  have chord (p : ℝ × ℝ) (h : (p.1-o.1)^2 + (p.2-o.2)^2 = R^2) :
      (a.1-p.1)^2 + (a.2-p.2)^2 =
        2 * ((a.1-o.1)*(a.1-p.1) + (a.2-o.2)*(a.2-p.2)) := by
    linear_combination h - ra
  have hi := chord_identity _ _ _ _ _ _ (chord b (rad b hb)) (chord c (rad c hc))
  rw [sub_sub_sub_cancel_left, sub_sub_sub_cancel_left, ra] at hi
  let D := (round a.1 - round b.1) * (round a.2 - round c.2) -
    (round a.2 - round b.2) * (round a.1 - round c.1)
  have det : (a.1-b.1)*(a.2-c.2) - (a.2-b.2)*(a.1-c.1) = (D : ℝ) := by
    obtain ⟨a₁, a₂, b₁, b₂, c₁, c₂⟩ := habclattice
    dsimp [D]
    push_cast
    rw [← a₁, ← a₂, ← b₁, ← b₂, ← c₁, ← c₂]
  rw [det] at hi
  obtain ⟨hne₁, hne₂, hne₃⟩ := habcneq
  have ab := chord_sq_pos hne₁
  have ac := chord_sq_pos hne₂
  have bc := chord_sq_pos hne₃
  have hd : D ≠ 0 := by
    intro he
    rw [he, Int.cast_zero, zero_pow (by decide : 2 ≠ 0), mul_zero] at hi
    exact (mul_pos (mul_pos ab ac) bc).ne hi.symm
  have hd' : (1 : ℝ) ≤ |(D : ℝ)| := by exact_mod_cast Int.one_le_abs hd
  apply (sq_le_sq₀ (by positivity) (by positivity)).mp
  rw [mul_pow (_ * √_) (√_) 2, mul_pow (√_) (√_) 2, Real.sq_sqrt ab.le, Real.sq_sqrt ac.le, Real.sq_sqrt bc.le, hi]
  calc
    _ = 4 * R^2 * 1^2 := by ring
    _ ≤ 4 * R^2 * |(D : ℝ)|^2 := by gcongr
    _ = _ := by rw [sq_abs]
