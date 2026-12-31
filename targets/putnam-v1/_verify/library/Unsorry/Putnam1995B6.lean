import Mathlib

section

open Set Nat Filter

private noncomputable def C95 (a : ℝ) (n : ℕ) := ⌈(n:ℝ) / a⌉₊
private noncomputable def E95 (a : ℝ) (n : ℕ) := (C95 a n : ℝ) - (n:ℝ) / a

private lemma range95 {a : ℝ} (ha : 0 < a) (n : ℕ) : E95 a n ∈ Icc (0:ℝ) 1 :=
  ⟨sub_nonneg.mpr (Nat.le_ceil _), by
    unfold E95 C95
    linarith [Nat.ceil_lt_add_one (show 0 ≤ (n:ℝ) / a by positivity)]⟩

private lemma card95 (n : ℕ) : (Ico 1 n).ncard = n-1 := by
  rw [← Finset.coe_Ico, ncard_coe_finset, Nat.card_Ico]

private lemma count95 {a : ℝ} (ha : 0 < a) (s : Set ℕ)
    (hs : s = {x : ℕ | ∃ n : ℕ, n ≥ 1 ∧ x = ⌊n * a⌋₊})
    (hpos : s ⊆ Ici 1) (n : ℕ) : (s ∩ Iio n).ncard = C95 a n - 1 := by
  have h₁ : 1 ≤ a := by
    have hmem : ⌊a⌋₊ ∈ s := by rw [hs]; exact ⟨1, le_rfl, by simp⟩
    exact (one_le_floor_iff _).mp (hpos hmem)
  let f (i : ℕ) := ⌊i * a⌋₊
  have hi : StrictMono f := by
    apply strictMono_nat_of_lt_succ
    intro i
    change f i + 1 ≤ f (i+1)
    apply Nat.le_floor
    unfold f
    push_cast
    linarith [Nat.floor_le (show 0 ≤ (i:ℝ) * a by positivity)]
  have he : s ∩ Iio n = f '' Ico 1 (C95 a n) := by
    rw [hs]
    ext x
    constructor
    · rintro ⟨⟨i,hi,rfl⟩,hx⟩
      exact ⟨i, ⟨hi, Nat.lt_ceil.mpr ((lt_div_iff₀ ha).mpr (Nat.lt_of_floor_lt hx))⟩, rfl⟩
    · rintro ⟨i,⟨hi,hu⟩,rfl⟩
      exact ⟨⟨i,hi,rfl⟩, (Nat.floor_lt (by positivity : 0 ≤ (i:ℝ) * a)).mpr
        ((lt_div_iff₀ ha).mp (Nat.lt_ceil.mp hu))⟩
  rw [he, ncard_image_of_injOn hi.injective.injOn, card95]

private lemma gap95 {a : ℝ} (ha : 0 < a) (m q : ℕ)
    (he : dist (E95 a q) (E95 a (m+q+1)) < 1 / a) :
    C95 a m + C95 a q ≤ C95 a (m+q+1) := by
  have hh : C95 a q ≤ C95 a (m+q+1) := by
    apply Nat.ceil_le_ceil
    exact div_le_div_of_nonneg_right (by exact_mod_cast (show q ≤ m+q+1 by omega)) ha.le
  rw [← Nat.le_sub_iff_add_le hh]
  apply Nat.ceil_le.mpr
  rw [Nat.cast_sub hh]
  rw [Real.dist_eq] at he
  have h := (abs_lt.mp he).2
  unfold E95 at h
  push_cast at h
  rw [add_div, add_div] at h
  linarith

private lemma pos95 {a : ℝ} (ha : 0 < a) {n : ℕ} (hn : 0 < n) : 0 < C95 a n := by
  exact Nat.ceil_pos.mpr (by positivity : 0 < (n:ℝ) / a)

end

open Filter Topology Real Nat

theorem putnam_1995_b6 (S : ℝ → Set ℕ)
  (hS : S = fun (α : ℝ) => {x : ℕ | ∃ n : ℕ, n ≥ 1 ∧ x = floor (n * α)}) :
  ¬ ∃ α β γ,
    α > 0 ∧ β > 0 ∧ γ > 0 ∧
    (S α) ∩ (S β) = ∅ ∧ (S β) ∩ (S γ) = ∅ ∧ (S α) ∩ (S γ) = ∅ ∧
    Set.Ici 1 = (S α) ∪ (S β) ∪ (S γ) := by
  rintro ⟨a,b,c,ha,hb,hc,hab,hbc,hac,hcover⟩
  have hpart (n : ℕ) (hn : 0 < n) : C95 a n + C95 b n + C95 c n = n+2 := by
    have he : Set.Ico 1 n = (S a ∩ Set.Iio n ∪ S b ∩ Set.Iio n) ∪ S c ∩ Set.Iio n := by
      rw [← Set.union_inter_distrib_right, ← Set.union_inter_distrib_right, ← hcover]
      rfl
    have hd₁ : Disjoint (S a ∩ Set.Iio n) (S b ∩ Set.Iio n) :=
      (Set.disjoint_iff_inter_eq_empty.mpr hab).mono Set.inter_subset_left Set.inter_subset_left
    have hd₂ : Disjoint (S a ∩ Set.Iio n ∪ S b ∩ Set.Iio n) (S c ∩ Set.Iio n) := by
      exact Set.disjoint_union_left.mpr
        ⟨(Set.disjoint_iff_inter_eq_empty.mpr hac).mono Set.inter_subset_left Set.inter_subset_left,
         (Set.disjoint_iff_inter_eq_empty.mpr hbc).mono Set.inter_subset_left Set.inter_subset_left⟩
    have hfin (r : ℝ) : (S r ∩ Set.Iio n).Finite :=
      (Set.finite_Iio n).subset Set.inter_subset_right
    have hs (r : ℝ) : S r = {x : ℕ | ∃ i : ℕ, i ≥ 1 ∧ x = ⌊i * r⌋₊} := by rw [hS]
    have hncard := card95 n
    rw [he, Set.ncard_union_eq hd₂ ((hfin a).union (hfin b)) (hfin c),
        Set.ncard_union_eq hd₁ (hfin a) (hfin b),
        count95 ha _ (hs a) (by rw [hcover]; exact fun _ h => Or.inl (Or.inl h)),
        count95 hb _ (hs b) (by rw [hcover]; exact fun _ h => Or.inl (Or.inr h)),
        count95 hc _ (hs c) (by rw [hcover]; exact fun _ h => Or.inr h)] at hncard
    have := pos95 ha hn
    have := pos95 hb hn
    have := pos95 hc hn
    omega
  let v (n : ℕ) := (E95 a n, E95 b n, E95 c n)
  have hv (n : ℕ) : v n ∈ (Set.Icc 0 1) ×ˢ ((Set.Icc 0 1) ×ˢ (Set.Icc 0 1)) :=
    ⟨range95 ha n, range95 hb n, range95 hc n⟩
  obtain ⟨_,_,idx,hidx,hlim⟩ := (isCompact_Icc.prod (isCompact_Icc.prod isCompact_Icc)).tendsto_subseq hv
  let ε := min (1/a) (min (1/b) (1/c))
  obtain ⟨N,hN⟩ := Metric.cauchySeq_iff.mp hlim.cauchySeq ε (by unfold ε; positivity)
  have hs := hN (N+1) (by omega) (N+3) (by omega)
  have hq : 0 < idx (N+1) := lt_of_le_of_lt (Nat.zero_le _) (hidx (Nat.lt_succ_self N))
  obtain ⟨m,hm,hp⟩ : ∃ m, 0 < m ∧ idx (N+3) = m + idx (N+1) + 1 := by
    have h₁ := hidx (by omega : N+1 < N+2)
    have h₂ := hidx (by omega : N+2 < N+3)
    exact ⟨idx (N+3) - idx (N+1) - 1, by omega, by omega⟩
  simp only [Function.comp_apply, hp, v, Prod.dist_eq, max_lt_iff] at hs
  simp only [ε, lt_min_iff] at hs
  have h₁ := gap95 ha m (idx (N+1)) hs.1.1
  have h₂ := gap95 hb m (idx (N+1)) hs.2.1.2.1
  have h₃ := gap95 hc m (idx (N+1)) hs.2.2.2.2
  have h₄ := hpart m hm
  have h₅ := hpart _ hq
  have h₆ := hpart (m + idx (N+1) + 1) (by omega)
  omega
