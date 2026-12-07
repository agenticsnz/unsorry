import Mathlib

open Set Function Filter Topology

theorem putnam_1964_b3 (f : ℝ → ℝ)
(hf : Continuous f ∧ ∀ α > 0, Tendsto (fun n : ℕ ↦ f (n * α)) atTop (𝓝 0))
: (Tendsto f atTop (𝓝 0)) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  let F : ℕ → Set ℝ := fun N => {α : ℝ | ∀ n : ℕ, N ≤ n → |f ((n : ℝ) * α)| ≤ ε / 2}
  have hF_closed : ∀ N : ℕ, IsClosed (F N) := by
    intro N
    have heq : F N = ⋂ (n : ℕ) (_ : N ≤ n),
        (fun α : ℝ => |f ((n : ℝ) * α)|) ⁻¹' Set.Iic (ε / 2) := by
      ext α; simp [F]
    rw [heq]
    refine isClosed_iInter fun n => isClosed_iInter fun _ => ?_
    exact isClosed_Iic.preimage (hf.1.comp (continuous_const.mul continuous_id)).abs
  let G : ℕ → Set ℝ := fun k => match k with
    | 0 => Set.Iic 0
    | N + 1 => F N
  have hG_closed : ∀ k : ℕ, IsClosed (G k) := by
    intro k
    cases k with
    | zero => exact isClosed_Iic
    | succ N => exact hF_closed N
  have hG_cover : (⋃ k : ℕ, G k) = Set.univ := by
    ext α
    simp only [Set.mem_iUnion, Set.mem_univ, iff_true]
    by_cases hα : 0 < α
    · have ht := hf.2 α hα
      rw [Metric.tendsto_atTop] at ht
      obtain ⟨N, hN⟩ := ht (ε / 2) (by positivity)
      refine ⟨N + 1, fun n hn => ?_⟩
      have h1 := hN n hn
      rw [Real.dist_eq, sub_zero] at h1
      exact h1.le
    · exact ⟨0, le_of_not_gt hα⟩
  have hdense : Dense (⋃ k : ℕ, interior (G k)) :=
    dense_iUnion_interior_of_closed hG_closed hG_cover
  have hne : (Set.Ioi (0 : ℝ) ∩ ⋃ k : ℕ, interior (G k)).Nonempty :=
    hdense.inter_open_nonempty (Set.Ioi 0) isOpen_Ioi ⟨1, by norm_num⟩
  obtain ⟨x, hx_pos, hx_u⟩ := hne
  simp only [Set.mem_iUnion] at hx_u
  obtain ⟨k, hxk⟩ := hx_u
  have hk_ne0 : k ≠ 0 := by
    intro hk0
    subst hk0
    have hle : x ∈ Set.Iic (0 : ℝ) := interior_subset hxk
    have hle' : x ≤ 0 := hle
    have hgt : 0 < x := hx_pos
    linarith
  obtain ⟨N, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hk_ne0
  have hx_nhds : F N ∈ 𝓝 x := mem_interior_iff_mem_nhds.mp hxk
  rw [Metric.mem_nhds_iff] at hx_nhds
  obtain ⟨δ, hδ_pos, hball⟩ := hx_nhds
  let r : ℝ := min (x / 2) (δ / 2)
  have hr_pos : 0 < r := lt_min (by linarith [show 0 < x from hx_pos]) (by linarith)
  let a : ℝ := x - r
  let b : ℝ := x + r
  have ha_pos : 0 < a := by
    have : r ≤ x / 2 := min_le_left _ _
    dsimp only [a]; linarith [show 0 < x from hx_pos]
  have hab : a < b := by dsimp only [a, b]; linarith
  have hIcc_sub : Set.Icc a b ⊆ F N := by
    intro t ht
    refine hball ?_
    rw [Metric.mem_ball, Real.dist_eq]
    have hr_le : r ≤ δ / 2 := min_le_right _ _
    rw [abs_lt]
    constructor <;> linarith [ht.1, ht.2]
  let M : ℕ := max (max N 1) (Nat.ceil (a / (b - a)) + 1)
  have hM_N : N ≤ M := le_trans (le_max_left _ _) (le_max_left _ _)
  have hM_pos : 1 ≤ M := le_trans (le_max_right _ _) (le_max_left _ _)
  have hM_ratio : a / (b - a) < (M : ℝ) := by
    have h1 : a / (b - a) ≤ (Nat.ceil (a / (b - a)) : ℝ) := Nat.le_ceil _
    have h2 : Nat.ceil (a / (b - a)) + 1 ≤ M := le_max_right _ _
    have h3 : (Nat.ceil (a / (b - a)) : ℝ) + 1 ≤ (M : ℝ) := by exact_mod_cast h2
    linarith
  refine ⟨(M : ℝ) * a, fun y hy => ?_⟩
  rw [Real.dist_eq, sub_zero]
  let n : ℕ := Nat.floor (y / a)
  have hn_ge_M : M ≤ n := by
    refine Nat.le_floor ?_
    rwa [le_div_iff₀ ha_pos]
  have hn_ge_N : N ≤ n := le_trans hM_N hn_ge_M
  have hn_pos : (0 : ℝ) < (n : ℝ) := by
    have : 1 ≤ n := le_trans hM_pos hn_ge_M
    exact_mod_cast (show 0 < n by omega)
  have hy_nonneg : 0 ≤ y / a := by
    have : 0 ≤ (M : ℝ) * a := by positivity
    exact div_nonneg (by linarith) ha_pos.le
  have hna_le : (n : ℝ) * a ≤ y := by
    have hfl : (n : ℝ) ≤ y / a := Nat.floor_le hy_nonneg
    rwa [le_div_iff₀ ha_pos] at hfl
  have hy_lt : y < ((n : ℝ) + 1) * a := by
    have hfl : y / a < (n : ℝ) + 1 := Nat.lt_floor_add_one (y / a)
    rwa [div_lt_iff₀ ha_pos] at hfl
  have hnb_ge : ((n : ℝ) + 1) * a ≤ (n : ℝ) * b := by
    have h1 : a / (b - a) < (n : ℝ) := lt_of_lt_of_le hM_ratio (by exact_mod_cast hn_ge_M)
    have h2 : a < (n : ℝ) * (b - a) := (div_lt_iff₀ (by linarith)).mp h1
    linarith
  have hdiv_mem : y / (n : ℝ) ∈ Set.Icc a b := by
    constructor
    · rwa [le_div_iff₀ hn_pos, mul_comm]
    · rw [div_le_iff₀ hn_pos, mul_comm]; linarith
  have hFN := hIcc_sub hdiv_mem n hn_ge_N
  rw [mul_div_cancel₀ y hn_pos.ne'] at hFN
  linarith
