import Mathlib

open Filter Topology

theorem putnam_1994_a1 (a : ℕ → ℝ)
    (ha : ∀ n ≥ 1, 0 < a n ∧ a n ≤ a (2 * n) + a (2 * n + 1)) :
    Tendsto (fun N : ℕ => ∑ n : Set.Icc 1 N, a n) atTop atTop := by
  let S (n : ℕ) := ∑ i ∈ Finset.Icc 1 n, a i
  have step (n : ℕ) : S (n + 1) = S n + a (n + 1) :=
    Finset.sum_Icc_succ_top (by omega) a
  have mono : Monotone S := by
    apply monotone_nat_of_le_succ
    intro n
    rw [step]
    exact le_add_of_nonneg_right (ha _ (by omega)).1.le
  -- Each pair of children contributes at least its parent.
  have grow (n : ℕ) : S n + a 1 ≤ S (2 * n + 1) := by
    induction n with
    | zero => simp [S]
    | succ n ih =>
      rw [show 2 * (n + 1) + 1 = 2 * n + 1 + 1 + 1 by omega,
        step (2 * n + 1 + 1), step (2 * n + 1), step n]
      have h := (ha (n + 1) (by omega)).2
      rw [show 2 * (n + 1) = 2 * n + 1 + 1 by omega] at h
      linarith
  have reach (k : ℕ) : ∃ n, (k : ℝ) * a 1 ≤ S n := by
    induction k with
    | zero => exact ⟨0, by simp [S]⟩
    | succ k ih =>
      obtain ⟨n, hn⟩ := ih
      refine ⟨2 * n + 1, ?_⟩
      push_cast
      linarith [grow n]
  apply tendsto_atTop.2
  intro b
  obtain ⟨k, hk⟩ := exists_nat_gt (b / a 1)
  obtain ⟨n, hn⟩ := reach k
  filter_upwards [eventually_ge_atTop n] with N hN
  rw [← Finset.sum_subtype (p := fun i => i ∈ Set.Icc 1 N) (Finset.Icc 1 N) (by simp) a]
  exact ((div_lt_iff₀ (ha 1 le_rfl).1).mp hk).le.trans (hn.trans (mono hN))
