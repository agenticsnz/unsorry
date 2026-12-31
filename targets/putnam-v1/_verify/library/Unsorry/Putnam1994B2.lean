import Mathlib

open Filter Topology
abbrev putnam_1994_b2_solution : Set ℝ := {c : ℝ | c < 243 / 8}

theorem putnam_1994_b2 (c : ℝ) :
  (∃ m b : ℝ,
    {x : ℝ | m * x + b = x ^ 4 + 9 * x ^ 3 + c * x ^ 2 + 9 * x + 4}.encard = 4)
  ↔ c ∈ putnam_1994_b2_solution := by
  change _ ↔ c < 243 / 8
  constructor
  · rintro ⟨m, b, h⟩
    obtain ⟨x, y, z, w, hxy, hxz, _, hyz, _, _, he⟩ := Set.encard_eq_four.mp h
    let P (t : ℝ) := t ^ 4 + 9 * t ^ 3 + c * t ^ 2 + 9 * t + 4
    have root (t : ℝ) (ht : t ∈ ({x, y, z, w} : Set ℝ)) : m * t + b = P t := by
      rw [← he] at ht
      exact ht
    -- The second divided difference at three distinct roots must vanish.
    have slope (u : ℝ) (hu : u ∈ ({x, y, z, w} : Set ℝ)) (hne : x ≠ u) :
        x ^ 3 + x ^ 2 * u + x * u ^ 2 + u ^ 3 +
          9 * (x ^ 2 + x * u + u ^ 2) + c * (x + u) + 9 - m = 0 := by
      have h1 := root x (by simp)
      have h2 := root u hu
      unfold P at h1 h2
      apply (mul_eq_zero.mp (show (x - u) * _ = 0 from ?_)).resolve_left (sub_ne_zero.mpr hne)
      linear_combination h2 - h1
    have diff : x ^ 2 + y ^ 2 + z ^ 2 + x * y + y * z + z * x + 9 * (x + y + z) + c = 0 := by
      apply (mul_eq_zero.mp (show (y - z) * _ = 0 from ?_)).resolve_left (sub_ne_zero.mpr hyz)
      linear_combination slope y (by simp) hxy - slope z (by simp) hxz
    nlinarith [sq_pos_of_ne_zero (sub_ne_zero.mpr hxy), sq_nonneg (x + y + 9 / 2),
      sq_nonneg (z + 9 / 4), sq_nonneg (x + y + z + 27 / 4)]
  · intro hc
    -- After translating by 9/4, choose the four roots symmetrically.
    let r := Real.sqrt ((243 / 8 - c) / 5)
    have hr : 0 < r := Real.sqrt_pos.mpr (by linarith)
    have hr2 : r ^ 2 = (243 / 8 - c) / 5 := Real.sq_sqrt (by linarith)
    let d : ℝ := 9 / 4
    let m := 9 - 4 * d ^ 3 + 10 * d * r ^ 2
    let b := 4 - d ^ 4 + 5 * d ^ 2 * r ^ 2 - 4 * r ^ 4
    refine ⟨m, b, Set.encard_eq_four.mpr ?_⟩
    refine ⟨r - d, -r - d, 2 * r - d, -2 * r - d, by linarith, by linarith,
      by linarith, by linarith, by linarith, by linarith, ?_⟩
    ext x
    have fac : x ^ 4 + 9 * x ^ 3 + c * x ^ 2 + 9 * x + 4 - (m * x + b) =
        (x - (r - d)) * ((x - (-r - d)) * ((x - (2 * r - d)) * (x - (-2 * r - d)))) := by
      unfold m b d
      linear_combination 5 * x ^ 2 * hr2
    simp only [Set.mem_setOf_eq, Set.mem_insert_iff, Set.mem_singleton_iff]
    rw [eq_comm, ← sub_eq_zero, fac]
    simp only [mul_eq_zero, sub_eq_zero]
