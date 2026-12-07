import Mathlib

open Matrix Filter Topology Set Nat

theorem putnam_1969_b5 (a : ℕ → ℝ)
    (ha : StrictMono a ∧ (∀ x : ℕ, a x > 0))
    (hinvasum : ∃ C : ℝ, Tendsto (fun n => ∑ i : Fin n, 1 / (a i)) atTop (𝓝 C))
    (k : ℝ → ℕ)
    (hk : k = fun x => {n | a n ≤ x}.ncard) :
    Tendsto (fun t => (k t : ℝ) / t) atTop (𝓝 0) := by
  subst hk
  rcases ha with ⟨_hmono, hpos⟩
  rcases hinvasum with ⟨C, hC⟩
  have hC_range : Tendsto (fun n => ∑ i ∈ Finset.range n, (1 : ℝ) / a i) atTop (𝓝 C) := by
    convert hC using 1
    ext n
    exact (Fin.sum_univ_eq_sum_range (fun i => (1 : ℝ) / a i) n).symm
  have hs_le : ∀ n : ℕ, ∑ i ∈ Finset.range n, (1 : ℝ) / a i ≤ C := by
    have hinc : Monotone (fun n => ∑ i ∈ Finset.range n, (1 : ℝ) / a i) :=
      monotone_nat_of_le_succ fun n => by
        rw [Finset.sum_range_succ]
        have := hpos n
        linarith [show (0 : ℝ) ≤ 1 / a n by positivity]
    exact fun n => ge_of_tendsto hC_range (Filter.eventually_atTop.mpr ⟨n, fun m hm => hinc hm⟩)
  have hsumm : Summable fun i => (1 : ℝ) / a i :=
    summable_of_sum_range_le (fun i => by have := hpos i; positivity) hs_le
  rw [Metric.tendsto_atTop]
  intro ε hε
  have htsum : Tendsto (fun N => ∑ i ∈ Finset.range N, (1 : ℝ) / a i) atTop
      (𝓝 (∑' i, (1 : ℝ) / a i)) := hsumm.hasSum.tendsto_sum_nat
  rw [Metric.tendsto_atTop] at htsum
  obtain ⟨N, hN⟩ := htsum (ε / 2) (by linarith)
  have htail : ∀ (S : Finset ℕ), (∀ i ∈ S, N ≤ i) →
      ∑ i ∈ S, (1 : ℝ) / a i < ε / 2 := by
    intro S hS
    let M := S.sup id + N + 1
    have hsub : S ⊆ Finset.Ico N M := by
      intro i hi
      rw [Finset.mem_Ico]
      refine ⟨hS i hi, ?_⟩
      have := Finset.le_sup (f := id) hi
      simp only [id] at this
      omega
    have hle1 : ∑ i ∈ S, (1 : ℝ) / a i ≤ ∑ i ∈ Finset.Ico N M, (1 : ℝ) / a i :=
      Finset.sum_le_sum_of_subset_of_nonneg hsub (fun i _ _ => by have := hpos i; positivity)
    have hsplit : ∑ i ∈ Finset.range N, (1 : ℝ) / a i + ∑ i ∈ Finset.Ico N M, (1 : ℝ) / a i =
        ∑ i ∈ Finset.range M, (1 : ℝ) / a i :=
      Finset.sum_range_add_sum_Ico _ (by omega)
    have hle_tsum : ∑ i ∈ Finset.range M, (1 : ℝ) / a i ≤ ∑' i, (1 : ℝ) / a i :=
      hsumm.sum_le_tsum (Finset.range M) (fun i _ => by have := hpos i; positivity)
    have hdistN := hN N (le_refl N)
    rw [Real.dist_eq, abs_lt] at hdistN
    linarith
  have hzero : Tendsto (fun i => (1 : ℝ) / a i) atTop (𝓝 0) := hsumm.tendsto_atTop_zero
  have hfin : ∀ t : ℝ, 0 < t → {n | a n ≤ t}.Finite := by
    intro t ht
    rw [Metric.tendsto_atTop] at hzero
    obtain ⟨K, hK⟩ := hzero (1 / (t + 1)) (by positivity)
    refine (Set.finite_lt_nat K).subset fun i hi => ?_
    simp only [mem_setOf_eq] at hi ⊢
    by_contra hge
    push_neg at hge
    have hd := hK i hge
    have hi_pos : 0 < a i := hpos i
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity)] at hd
    have hinv : 1 / (t + 1) ≤ 1 / a i := one_div_le_one_div_of_le hi_pos (by linarith)
    linarith
  refine ⟨max (2 * (N : ℝ) / ε + 1) 1, fun t ht => ?_⟩
  have ht_pos : 0 < t := lt_of_lt_of_le one_pos (le_trans (le_max_right _ _) ht)
  have ht_gt : 2 * (N : ℝ) / ε < t := by
    have := le_trans (le_max_left _ _) ht; linarith
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity)]
  let F : Finset ℕ := (hfin t ht_pos).toFinset
  have hFcard : ({n | a n ≤ t} : Set ℕ).ncard = F.card := by
    rw [← Set.ncard_coe_finset F, (hfin t ht_pos).coe_toFinset]
  dsimp only
  rw [hFcard]
  let F₁ : Finset ℕ := F.filter (· < N)
  let F₂ : Finset ℕ := F.filter (fun i => ¬ i < N)
  have hFsplit : F.card = F₁.card + F₂.card := (Finset.card_filter_add_card_filter_not _).symm
  have hF₁_le : F₁.card ≤ N := by
    have : F₁ ⊆ Finset.range N := fun i hi =>
      Finset.mem_range.mpr (Finset.mem_filter.mp hi).2
    simpa using Finset.card_le_card this
  have hF₁_bound : (F₁.card : ℝ) / t < ε / 2 := by
    have h1 : (F₁.card : ℝ) / t ≤ (N : ℝ) / t :=
      div_le_div_of_nonneg_right (by exact_mod_cast hF₁_le) ht_pos.le
    have h2 : (N : ℝ) / t < ε / 2 := by
      rw [div_lt_div_iff₀ ht_pos (by norm_num)]
      have := (div_lt_iff₀ hε).mp ht_gt
      linarith
    linarith
  have hF₂_bound : (F₂.card : ℝ) / t < ε / 2 := by
    have hsum_ge : (F₂.card : ℝ) / t ≤ ∑ i ∈ F₂, (1 : ℝ) / a i := by
      have hterm : ∀ i ∈ F₂, (1 : ℝ) / t ≤ (1 : ℝ) / a i := fun i hi =>
        one_div_le_one_div_of_le (hpos i)
          ((hfin t ht_pos).mem_toFinset.mp (Finset.mem_filter.mp hi).1)
      calc (F₂.card : ℝ) / t = ∑ _i ∈ F₂, (1 : ℝ) / t := by
              rw [Finset.sum_const, nsmul_eq_mul, div_eq_mul_inv, one_div]
        _ ≤ ∑ i ∈ F₂, (1 : ℝ) / a i := Finset.sum_le_sum hterm
    have hlt := htail F₂ fun i hi => by have := (Finset.mem_filter.mp hi).2; omega
    linarith
  rw [hFsplit, Nat.cast_add, add_div]
  linarith
