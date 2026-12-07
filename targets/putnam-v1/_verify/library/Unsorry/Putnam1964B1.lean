import Mathlib

open Set Function Filter Topology

theorem putnam_1964_b1 (a b : ℕ → ℕ)
    (h : ∀ n, 0 < a n)
    (h' : Summable fun n ↦ (1 : ℝ) / a n)
    (h'' : ∀ n, b n = {k | a k ≤ n}.ncard) :
    Tendsto (fun n ↦ (b n : ℝ) / n) atTop (𝓝 0) := by
  rw [Metric.tendsto_atTop]
  intro ε hε
  have htsum : Tendsto (fun N => ∑ k ∈ Finset.range N, (1 : ℝ) / a k) atTop
      (𝓝 (∑' k, (1 : ℝ) / a k)) := h'.hasSum.tendsto_sum_nat
  rw [Metric.tendsto_atTop] at htsum
  obtain ⟨N, hN⟩ := htsum (ε / 2) (by linarith)
  have htail : ∀ (S : Finset ℕ), (∀ k ∈ S, N ≤ k) →
      ∑ k ∈ S, (1 : ℝ) / a k < ε / 2 := by
    intro S hS
    let M := S.sup id + N + 1
    have hsub : S ⊆ Finset.Ico N M := by
      intro k hk
      rw [Finset.mem_Ico]
      refine ⟨hS k hk, ?_⟩
      have := Finset.le_sup (f := id) hk
      simp only [id] at this
      omega
    have hle1 : ∑ k ∈ S, (1 : ℝ) / a k ≤ ∑ k ∈ Finset.Ico N M, (1 : ℝ) / a k :=
      Finset.sum_le_sum_of_subset_of_nonneg hsub (fun k _ _ => by positivity)
    have hsplit : ∑ k ∈ Finset.range N, (1 : ℝ) / a k + ∑ k ∈ Finset.Ico N M, (1 : ℝ) / a k =
        ∑ k ∈ Finset.range M, (1 : ℝ) / a k :=
      Finset.sum_range_add_sum_Ico _ (by omega)
    have hle_tsum : ∑ k ∈ Finset.range M, (1 : ℝ) / a k ≤ ∑' k, (1 : ℝ) / a k :=
      h'.sum_le_tsum (Finset.range M) (fun k _ => by positivity)
    have hdistN := hN N (le_refl N)
    rw [Real.dist_eq, abs_lt] at hdistN
    linarith
  have hzero : Tendsto (fun k => (1 : ℝ) / a k) atTop (𝓝 0) := h'.tendsto_atTop_zero
  have hfin : ∀ n : ℕ, {k | a k ≤ n}.Finite := by
    intro n
    rw [Metric.tendsto_atTop] at hzero
    obtain ⟨K, hK⟩ := hzero (1 / ((n : ℝ) + 1)) (by positivity)
    refine (Set.finite_lt_nat K).subset fun k hk => ?_
    simp only [mem_setOf_eq] at hk ⊢
    by_contra hge
    push_neg at hge
    have hd := hK k hge
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity)] at hd
    have hinv : (1 : ℝ) / ((n : ℝ) + 1) ≤ (1 : ℝ) / a k := by
      apply one_div_le_one_div_of_le
      · exact_mod_cast h k
      · have : (a k : ℝ) ≤ (n : ℝ) := by exact_mod_cast hk
        linarith
    linarith
  obtain ⟨N₀, hN₀⟩ := exists_nat_gt (2 * (N : ℝ) / ε)
  refine ⟨max N₀ 1, fun n hn => ?_⟩
  have hn1 : 1 ≤ n := le_trans (le_max_right _ _) hn
  have hn_pos : (0 : ℝ) < n := by exact_mod_cast hn1
  have hn_gt : 2 * (N : ℝ) / ε < n := lt_of_lt_of_le hN₀ (by exact_mod_cast le_trans (le_max_left _ _) hn)
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity), h'' n]
  let F : Finset ℕ := (hfin n).toFinset
  have hFcard : ({k | a k ≤ n} : Set ℕ).ncard = F.card := by
    rw [← Set.ncard_coe_finset F, (hfin n).coe_toFinset]
  rw [hFcard]
  let F₁ : Finset ℕ := F.filter (· < N)
  let F₂ : Finset ℕ := F.filter (fun k => ¬ k < N)
  have hFsplit : F.card = F₁.card + F₂.card := (Finset.card_filter_add_card_filter_not _).symm
  have hF₁_le : F₁.card ≤ N := by
    have : F₁ ⊆ Finset.range N := fun k hk =>
      Finset.mem_range.mpr (Finset.mem_filter.mp hk).2
    simpa using Finset.card_le_card this
  have hF₂_bound : (F₂.card : ℝ) / n < ε / 2 := by
    have hsum_ge : (F₂.card : ℝ) / n ≤ ∑ k ∈ F₂, (1 : ℝ) / a k := by
      have hterm : ∀ k ∈ F₂, (1 : ℝ) / n ≤ (1 : ℝ) / a k := by
        intro k hk
        have hka : a k ≤ n := by
          have := (Finset.mem_filter.mp hk).1
          exact (hfin n).mem_toFinset.mp this
        exact one_div_le_one_div_of_le (by exact_mod_cast h k) (by exact_mod_cast hka)
      calc (F₂.card : ℝ) / n = ∑ _k ∈ F₂, (1 : ℝ) / n := by
              rw [Finset.sum_const, nsmul_eq_mul, div_eq_mul_inv, one_div]
        _ ≤ ∑ k ∈ F₂, (1 : ℝ) / a k := Finset.sum_le_sum hterm
    have hlt := htail F₂ fun k hk => by
      have := (Finset.mem_filter.mp hk).2; omega
    linarith
  have hF₁_bound : (F₁.card : ℝ) / n < ε / 2 := by
    have h1 : (F₁.card : ℝ) / n ≤ (N : ℝ) / n :=
      div_le_div_of_nonneg_right (by exact_mod_cast hF₁_le) hn_pos.le
    have h2 : (N : ℝ) / n < ε / 2 := by
      rw [div_lt_div_iff₀ hn_pos (by norm_num)]
      have := (div_lt_iff₀ hε).mp hn_gt
      linarith
    linarith
  rw [hFsplit, Nat.cast_add, add_div]
  linarith
