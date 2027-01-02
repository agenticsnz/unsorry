import Mathlib

open MvPolynomial Real Nat Filter Topology
abbrev putnam_1987_b4_solution : Prop × ℝ × Prop × ℝ := (True, -1, True, 0)

theorem putnam_1987_b4 (x y : ℕ → ℝ)
    (hxy1 : (x 1, y 1) = (0.8, 0.6))
    (hx : ∀ n ≥ 1, x (n + 1) = (x n) * cos (y n) - (y n) * sin (y n))
    (hy : ∀ n ≥ 1, y (n + 1) = (x n) * sin (y n) + (y n) * cos (y n)) :
    let (existsx, limx, existsy, limy) := putnam_1987_b4_solution
    ((∃ c : ℝ, Tendsto x atTop (𝓝 c)) → existsx) ∧
    (existsx → Tendsto x atTop (𝓝 limx)) ∧
    ((∃ c : ℝ, Tendsto y atTop (𝓝 c)) → existsy) ∧
    (existsy → Tendsto y atTop (𝓝 limy)) := by
  -- After n rotations the point has angle t n.
  let t : ℕ → ℝ := Nat.rec (arccos 0.8) (fun _ a => a + sin a)
  have base : t 0 = arccos 0.8 := rfl
  have step (n : ℕ) : t (n+1) = t n + sin (t n) := rfl
  have rep (n : ℕ) : x (n+1) = cos (t n) ∧ y (n+1) = sin (t n) := by
    induction n with
    | zero =>
      rw [Prod.mk.injEq] at hxy1
      rw [base, cos_arccos (by norm_num) (by norm_num), sin_arccos]
      refine ⟨hxy1.1, hxy1.2.trans ?_⟩
      symm
      exact (Real.sqrt_eq_iff_mul_self_eq_of_pos (by norm_num)).mpr (by norm_num)
    | succ n ih =>
      rw [hx (n+1) (by omega),hy (n+1) (by omega),ih.1,ih.2,step,cos_add,sin_add]
      exact ⟨rfl,add_comm _ _⟩
  have bounds (n : ℕ) : 0 < t n ∧ t n ≤ π := by
    induction n with
    | zero => rw [base]; exact ⟨arccos_pos.mpr (by norm_num),arccos_le_pi _⟩
    | succ n ih =>
      rw [step]
      have h := Real.sin_le (sub_nonneg.mpr ih.2)
      rw [sin_pi_sub] at h
      exact ⟨add_pos_of_pos_of_nonneg ih.1
        (sin_nonneg_of_nonneg_of_le_pi ih.1.le ih.2), by linarith⟩
  have mono : Monotone t := monotone_nat_of_le_succ fun n => by
    rw [step]
    exact le_add_of_nonneg_right (sin_nonneg_of_nonneg_of_le_pi (bounds n).1.le (bounds n).2)
  have bd : BddAbove (Set.range t) := ⟨π,by rintro _ ⟨i,rfl⟩; exact (bounds i).2⟩
  let L := ⨆ i, t i
  have lim : Tendsto t atTop (𝓝 L) := tendsto_atTop_ciSup mono bd
  have fixed : L + sin L = L := by
    have h := lim.add (Real.continuous_sin.continuousAt.tendsto.comp lim)
    exact tendsto_nhds_unique h (lim.comp (tendsto_add_atTop_nat 1))
  have last : L = π := by
    have hl : L ≤ π := ciSup_le fun i => (bounds i).2
    have hp : 0 < L := (bounds 0).1.trans_le (le_ciSup bd 0)
    exact hl.eq_or_lt.resolve_right (fun h => by linarith [sin_pos_of_pos_of_lt_pi hp h])
  rw [last] at lim
  refine ⟨fun _ => trivial,fun _ => ?_,fun _ => trivial,fun _ => ?_⟩
  · apply (tendsto_add_atTop_iff_nat 1).mp
    have h := Real.continuous_cos.continuousAt.tendsto.comp lim
    rw [Real.cos_pi] at h
    exact h.congr (fun i => (rep i).1.symm)
  · apply (tendsto_add_atTop_iff_nat 1).mp
    have h := Real.continuous_sin.continuousAt.tendsto.comp lim
    rw [Real.sin_pi] at h
    exact h.congr (fun i => (rep i).2.symm)
