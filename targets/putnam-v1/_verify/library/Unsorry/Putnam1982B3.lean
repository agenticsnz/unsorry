import Mathlib

section

open Filter Topology

private noncomputable def D82 (n : ℕ) :=
  let k : ℝ := Nat.sqrt n
  ((n : ℝ)+1)*k - k*(k+1)*(2*k+1)/6

private lemma jump82 (n : ℕ) : Nat.sqrt (n+1) = Nat.sqrt n ∨
    (Nat.sqrt (n+1) = Nat.sqrt n + 1 ∧ (Nat.sqrt n + 1)^2 = n+1) := by
  have lo := Nat.sqrt_le_sqrt (Nat.le_succ n)
  have hi := Nat.sqrt_succ_le_succ_sqrt n
  rcases lo.eq_or_lt with h|h
  · exact Or.inl h.symm
  · have he : Nat.sqrt (n+1) = Nat.sqrt n + 1 := le_antisymm hi h
    have hp := Nat.sqrt_le' (n+1)
    rw [he] at hp
    exact Or.inr ⟨he, le_antisymm hp (Nat.sqrt_lt'.mp (Nat.lt_succ_self _))⟩

private lemma dstep82 (n : ℕ) : D82 (n+1) - D82 n = Nat.sqrt (n+1) := by
  unfold D82
  dsimp only
  rcases jump82 n with h|⟨h,hk⟩
  · rw [h]
    push_cast
    ring
  · rw [h]
    have e : ((n : ℝ) + 1) = ((Nat.sqrt n : ℝ) + 1) ^ 2 := by exact_mod_cast hk.symm
    push_cast
    rw [e]
    ring

private lemma sum82 (f g : ℕ → ℝ) (he : ∀ i, g (i+1) = f (i+1) - f i) (n : ℕ) :
    ∑ i : Finset.Icc 1 n, g i = f n - f 0 := by
  rw [Finset.sum_coe_sort]
  induction n with
  | zero => simp
  | succ n ih =>
    rw [Finset.sum_Icc_succ_top (by omega : 1 ≤ n+1), ih, he]
    ring

private lemma count82 (n : ℕ) :
    ({(c, d) : Finset.Icc 1 n × Finset.Icc 1 n | ∃ m : ℕ, m^2 = c + d}.ncard : ℝ)
      = D82 (2*n) - 2 * D82 n := by
  classical
  let f (i : ℕ) : ℝ := if ∃ m : ℕ, m^2 = i then 1 else 0
  have he (i : ℕ) : f (i+1) = (Nat.sqrt (i+1) : ℝ) - Nat.sqrt i := by
    unfold f
    rcases jump82 i with h|⟨h,hk⟩
    · have hn : ¬∃ m : ℕ, m^2 = i+1 := by
        rintro ⟨m,hm⟩
        have hl : m = Nat.sqrt i := by rw [← h, ← hm, Nat.sqrt_eq']
        rw [hl] at hm
        have := Nat.sqrt_le' i
        omega
      rw [if_neg hn, h, sub_self]
    · rw [if_pos ⟨_,hk⟩, h]
      push_cast
      ring
  have row (c : ℕ) : ∑ d : Finset.Icc 1 n, f (c + d) =
      (Nat.sqrt (c+n) : ℝ) - Nat.sqrt c := by
    simpa only [Nat.add_zero] using
      sum82 (fun i => Nat.sqrt (c+i)) (fun i => f (c+i))
        (fun i => by simp only [← Nat.add_assoc, he]) n
  rw [Set.ncard_eq_toFinset_card', Set.toFinset_setOf, Finset.natCast_card_filter,
    Fintype.sum_prod_type]
  trans ∑ c : Finset.Icc 1 n, ∑ d : Finset.Icc 1 n, f (c + d)
  · refine Finset.sum_congr rfl (fun c _ => Finset.sum_congr rfl (fun d _ => ?_))
    dsimp only
    by_cases hz : ∃ m : ℕ, m^2 = (c:ℕ) + d <;> simp [f, hz]
  simp_rw [row]
  have h := sum82 (fun i => D82 (i+n) - D82 i)
    (fun i => (Nat.sqrt (i+n) : ℝ) - Nat.sqrt i)
    (fun i => by
      dsimp only
      rw [show i+1+n = i+n+1 by omega, ← dstep82, ← dstep82 i]
      ring) n
  rw [h, Nat.zero_add, ← two_mul, show D82 0 = 0 by simp [D82]]
  ring

private lemma approx82 :
    Tendsto (fun n : ℕ => D82 n / (Real.sqrt n)^3) atTop (𝓝 (2/3 : ℝ)) := by
  have ht : Tendsto (fun n : ℕ => Real.sqrt n) atTop atTop :=
    Real.tendsto_sqrt_atTop.comp tendsto_natCast_atTop_atTop
  have hu : Tendsto (fun n : ℕ => (Real.sqrt n)⁻¹) atTop (𝓝 0) := ht.inv_tendsto_atTop
  have hv : Tendsto (fun n : ℕ => (Nat.sqrt n : ℝ) / Real.sqrt n) atTop (𝓝 1) := by
    simpa only [Function.comp_def, Real.nat_floor_real_sqrt_eq_nat_sqrt] using
      tendsto_nat_floor_div_atTop.comp ht
  have h := (((hu.pow 2).const_add 1).mul hv).sub
    (((hv.mul (hv.add hu)).mul ((hv.const_mul 2).add hu)).div_const 6)
  norm_num at h
  refine h.congr' ?_
  filter_upwards [eventually_gt_atTop (0:ℕ)] with n hn
  have hp : 0 < Real.sqrt n := by positivity
  unfold D82
  dsimp only
  field_simp
  rw [Real.sq_sqrt (by positivity : 0 ≤ (n:ℝ))]
  ring

end

open Set Function Filter Topology Polynomial Real
noncomputable abbrev putnam_1982_b3_solution : ℝ := 4/3 * (Real.sqrt 2 - 1)

theorem putnam_1982_b3 (p : ℕ → ℝ)
(hp : p = fun n : ℕ => ({(c, d) : Finset.Icc 1 n × Finset.Icc 1 n | ∃ m : ℕ, m^2 = c + d}.ncard : ℝ) / n^2)
: Tendsto (fun n : ℕ => p n * Real.sqrt n) atTop (𝓝 putnam_1982_b3_solution) := by
  have ht : Tendsto (fun n : ℕ => 2*n) atTop atTop :=
    tendsto_atTop_mono (f := id) (fun n => by dsimp; omega) tendsto_id
  have h := ((approx82.comp ht).mul_const (Real.sqrt 2 ^ 3)).sub (approx82.const_mul 2)
  rw [show 2 / 3 * Real.sqrt 2 ^ 3 - 2 * (2 / 3) = putnam_1982_b3_solution by
    unfold putnam_1982_b3_solution
    rw [pow_succ, Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2)]
    ring] at h
  refine h.congr' ?_
  filter_upwards [eventually_gt_atTop (0:ℕ)] with n hn
  simp only [Function.comp_apply, hp, count82, Nat.cast_mul, Nat.cast_ofNat,
    Real.sqrt_mul (by norm_num : (0:ℝ) ≤ 2)]
  have hpos : 0 < Real.sqrt n := by positivity
  field_simp
  rw [show Real.sqrt n ^ 4 = (n:ℝ)^2 by
    rw [show (4:ℕ) = 2 * 2 by decide, pow_mul, Real.sq_sqrt (by positivity)]]
  ring
