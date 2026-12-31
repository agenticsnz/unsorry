import Mathlib

open Set Filter Topology

theorem putnam_1988_a5 : (∃ f : ℝ → ℝ, (∀ x > 0, f (f x) = 6 * x - f x ∧ f x > 0) ∧ (∀ g : ℝ → ℝ, (∀ x > 0, g (g x) = 6 * x - g x ∧ g x > 0) → (∀ x > 0, f x = g x))) := by
  refine ⟨fun x => 2 * x, ?_, ?_⟩
  · intro x hx
    exact ⟨by ring, by positivity⟩
  intro g hg
  -- The error is multiplied by −3 at each step, while g x + 3*x doubles.
  have bound (n : ℕ) (x : ℝ) (hx : 0 < x) :
      (3 / 2 : ℝ) ^ n * |g x - 2 * x| ≤ g x + 3 * x := by
    induction n generalizing x with
    | zero =>
      rw [pow_zero, one_mul, abs_le]
      constructor <;> linarith [(hg x hx).2]
    | succ n ih =>
      specialize ih (g x) (hg x hx).2
      rw [(hg x hx).1, show 6 * x - g x - 2 * g x = -3 * (g x - 2 * x) by ring,
        abs_mul, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 3)] at ih
      rw [pow_succ]
      linarith
  intro x hx
  by_contra h
  have hpos : 0 < |g x - 2 * x| := abs_pos.mpr (sub_ne_zero.mpr (Ne.symm h))
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt ((g x + 3 * x) / |g x - 2 * x|)
    (by norm_num : (1 : ℝ) < 3 / 2)
  exact (not_lt_of_ge (bound n x hx)) ((div_lt_iff₀ hpos).mp hn)
