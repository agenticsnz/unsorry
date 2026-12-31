import Mathlib

section

private lemma chordSq (a b : EuclideanSpace ℝ (Fin 2)) :
    dist a b ^ 2 = (a 0 - b 0)^2 + (a 1 - b 1)^2 := by
  simp [EuclideanSpace.dist_sq_eq, Fin.sum_univ_two, Real.dist_eq, sq_abs]

private lemma chordProduct (a b c d x y r : ℝ)
    (h₀ : x^2 + y^2 = r^2)
    (h₁ : (a-x)^2 + (b-y)^2 = r^2)
    (h₂ : (c-x)^2 + (d-y)^2 = r^2) :
    (a^2 + b^2) * (c^2 + d^2) * ((a-c)^2 + (b-d)^2) =
      4 * (a*d-b*c)^2 * r^2 := by
  have hx : (a^2 + b^2)*d - (c^2 + d^2)*b = 2*(a*d-b*c)*x := by
    linear_combination d * h₁ - b * h₂ + (b-d) * h₀
  have hy : (c^2 + d^2)*a - (a^2 + b^2)*c = 2*(a*d-b*c)*y := by
    linear_combination a * h₂ - c * h₁ + (c-a) * h₀
  calc
    _ = ((a^2 + b^2)*d - (c^2 + d^2)*b)^2 +
        ((c^2 + d^2)*a - (a^2 + b^2)*c)^2 := by ring
    _ = _ := by rw [hx, hy, ← h₀]; ring

end

open Topology Filter

theorem putnam_2000_a5 (r : ℝ)
  (z : EuclideanSpace ℝ (Fin 2))
  (p : Fin 3 → (EuclideanSpace ℝ (Fin 2)))
  (rpos : r > 0)
  (pdiff : ∀ n m, (n ≠ m) → (p n ≠ p m))
  (pint : ∀ n i, p n i = round (p n i))
  (pcirc : ∀ n, p n ∈ Metric.sphere z r) :
  ∃ n m, (n ≠ m) ∧ (dist (p n) (p m) ≥ r ^ ((1 : ℝ) / 3)) := by
  let u (i : Fin 3) (j : Fin 2) := p i j - p 0 j
  let v (j : Fin 2) := z j - p 0 j
  let k (i : Fin 3) (j : Fin 2) := round (p i j) - round (p 0 j)
  let D := k 1 0 * k 2 1 - k 1 1 * k 2 0
  have ku (i j) : (k i j : ℝ) = u i j := by
    dsimp [k, u]
    rw [Int.cast_sub, ← pint, ← pint]
  have h0 : v 0 ^ 2 + v 1 ^ 2 = r ^ 2 := by
    change (z 0 - p 0 0)^2 + (z 1 - p 0 1)^2 = _
    rw [← chordSq, dist_comm, Metric.mem_sphere.mp (pcirc 0)]
  have hc (i) : (u i 0 - v 0)^2 + (u i 1 - v 1)^2 = r^2 := by
    dsimp [u, v]
    rw [sub_sub_sub_cancel_right, sub_sub_sub_cancel_right, ← chordSq,
      Metric.mem_sphere.mp (pcirc i)]
  have prodEq : dist (p 1) (p 0)^2 * dist (p 2) (p 0)^2 * dist (p 1) (p 2)^2 =
      4 * (D : ℝ)^2 * r^2 := by
    have h := chordProduct _ _ _ _ _ _ _ h0 (hc 1) (hc 2)
    dsimp [u] at h
    rw [sub_sub_sub_cancel_right, sub_sub_sub_cancel_right] at h
    rw [chordSq, chordSq, chordSq]
    unfold D
    rw [Int.cast_sub, Int.cast_mul, Int.cast_mul, ku, ku, ku, ku]
    exact h
  have hp (i j) (h : i ≠ j) : 0 < dist (p i) (p j) := dist_pos.mpr (pdiff i j h)
  have hD : D ≠ 0 := by
    intro he
    have h := mul_pos (mul_pos (sq_pos_of_pos (hp 1 0 (by decide)))
      (sq_pos_of_pos (hp 2 0 (by decide)))) (sq_pos_of_pos (hp 1 2 (by decide)))
    simp [prodEq, he] at h
  have hD' : (1 : ℝ) ≤ |(D : ℝ)| := by
    exact_mod_cast (show 1 ≤ |D| from Int.add_one_le_of_lt (abs_pos.mpr hD))
  have lower : r^2 ≤ 4 * (D : ℝ)^2 * r^2 := by
    apply le_mul_of_one_le_left (sq_nonneg _)
    nlinarith [sq_abs (D : ℝ)]
  by_contra! h
  let t := r ^ ((1 : ℝ) / 3)
  have ht : t^3 = r := by
    unfold t
    rw [← Real.rpow_mul_natCast rpos.le]
    norm_num
  have bound (i j) (hne : i ≠ j) : dist (p i) (p j)^2 < t^2 :=
    pow_lt_pow_left₀ (h i j hne) dist_nonneg (by decide)
  have hlt := mul_lt_mul_of_pos_right (bound 1 0 (by decide))
    (sq_pos_of_pos (hp 2 0 (by decide)))
  have hlt' := hlt.trans_le (mul_le_mul_of_nonneg_left
    (bound 2 0 (by decide)).le (sq_nonneg t))
  have final := (mul_lt_mul_of_pos_right hlt'
    (sq_pos_of_pos (hp 1 2 (by decide)))).trans_le
      (mul_le_mul_of_nonneg_left (bound 1 2 (by decide)).le
        (mul_nonneg (sq_nonneg t) (sq_nonneg t)))
  rw [prodEq, show t^2 * t^2 * t^2 = r^2 from by calc
    _ = (t^3)^2 := by ring
    _ = _ := by rw [ht]] at final
  exact (not_lt_of_ge lower) final
