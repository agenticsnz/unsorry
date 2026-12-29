import Mathlib

open BigOperators Real Nat Topology Rat

private lemma reciprocalBound (x y : ℝ) (hx : 0 < x) (hy : 0 < y) :
    1 / x + 1 / x ≤ y / x ^ 2 + 1 / y := by
  field_simp
  linarith only [sq_nonneg (x - y)]

-- Among equally many distinct positive integers the initial segment maximizes the reciprocal sum.
private lemma initialSegmentBound (n : ℕ) (hn : 0 < n) (t : Finset ℕ)
    (ht : ∀ i ∈ t, 0 < i) (hcard : t.card = (Finset.Icc 1 n).card) :
    (∑ i ∈ t, (1 : ℝ) / i) ≤ ∑ i ∈ Finset.Icc 1 n, (1 : ℝ) / i := by
  let s := Finset.Icc 1 n
  let f := fun i : ℕ => (1 : ℝ) / i
  have heq : (t \ s).card = (s \ t).card := by
    change t.card = s.card at hcard
    rw [Finset.card_sdiff, Finset.card_sdiff, hcard, Finset.inter_comm]
  have hdiff : (∑ i ∈ t \ s, f i) ≤ ∑ i ∈ s \ t, f i := by
    calc
      _ ≤ ∑ _i ∈ t \ s, (1 : ℝ) / n := by
        refine Finset.sum_le_sum fun i hi => ?_
        obtain ⟨hit, his⟩ := Finset.mem_sdiff.mp hi
        have hip := ht i hit
        have hni : n ≤ i := by
          simp only [s, Finset.mem_Icc] at his
          omega
        exact one_div_le_one_div_of_le (by positivity) (by exact_mod_cast hni)
      _ = ∑ _i ∈ s \ t, (1 : ℝ) / n := by rw [Finset.sum_const, Finset.sum_const, heq]
      _ ≤ _ := by
        refine Finset.sum_le_sum fun i hi => ?_
        obtain ⟨hl, hu⟩ := Finset.mem_Icc.mp (Finset.mem_sdiff.mp hi).1
        have hip : 0 < i := hl
        exact one_div_le_one_div_of_le (by positivity) (by exact_mod_cast hu)
  change (∑ i ∈ t, f i) ≤ ∑ i ∈ s, f i
  rw [← Finset.sum_inter_add_sum_diff t s f, ← Finset.sum_inter_add_sum_diff s t f,
    Finset.inter_comm t s]
  exact add_le_add le_rfl hdiff

theorem imo_1978_p5 (n : ℕ) (a : ℕ → ℕ) (h₀ : Function.Injective a) (h₁ : a 0 = 0) (h₂ : 0 < n) :
  (∑ k ∈ Finset.Icc 1 n, (1 : ℝ) / k) ≤ ∑ k ∈ Finset.Icc 1 n, (a k : ℝ) / k ^ 2 := by
  let s := Finset.Icc 1 n
  have ha (k : ℕ) (hk : k ∈ s) : 0 < a k := by
    have hk1 := (Finset.mem_Icc.mp hk).1
    apply Nat.pos_of_ne_zero
    intro he
    have := h₀ (he.trans h₁.symm)
    omega
  have ht : ∀ i ∈ s.image a, 0 < i := by
    intro i hi
    obtain ⟨k, hk, rfl⟩ := Finset.mem_image.mp hi
    exact ha k hk
  have hu := initialSegmentBound n h₂ (s.image a) ht (Finset.card_image_of_injective s h₀)
  rw [Finset.sum_image h₀.injOn] at hu
  have hs : (∑ k ∈ s, ((1 : ℝ) / k + 1 / k)) ≤
      ∑ k ∈ s, ((a k : ℝ) / k ^ 2 + 1 / (a k : ℝ)) := by
    refine Finset.sum_le_sum fun k hk => ?_
    have hk0 : 0 < k := (Finset.mem_Icc.mp hk).1
    have ha0 := ha k hk
    exact reciprocalBound _ _ (by positivity) (by positivity)
  simp only [Finset.sum_add_distrib] at hs
  unfold s at hu hs
  linarith only [hu, hs]
