import Mathlib

section

open Set

private lemma manyShifts (A : Set ℕ) (ha : A.Nonempty)
    (step : ∀ m : ℕ, ∃ t > m, ∀ u ≤ m, ∀ x y : A, t + x.val ≠ u + y.val)
    (k : ℕ) : ∃ s : Finset ℕ, ∃ m : ℕ, s.card = k + 1 ∧ (∀ t ∈ s, t ≤ m) ∧
      ∀ t ∈ s, ∀ u ∈ s, ∀ x y : A, t + x.val = u + y.val → t = u := by
  induction k with
  | zero =>
    obtain ⟨a, _⟩ := ha
    exact ⟨{a}, a, by simp⟩
  | succ k ih =>
    obtain ⟨s, m, hs, hm, hi⟩ := ih
    obtain ⟨t, ht, h⟩ := step m
    have hts : t ∉ s := fun hmem => ht.not_ge (hm t hmem)
    refine ⟨insert t s, t, by rw [Finset.card_insert_of_notMem hts, hs], ?_, ?_⟩
    · intro u hu
      rcases Finset.mem_insert.mp hu with rfl | hu
      · exact le_rfl
      · exact (hm u hu).trans ht.le
    · intro u hu v hv x y e
      rcases Finset.mem_insert.mp hu with rfl | hmu <;>
        rcases Finset.mem_insert.mp hv with rfl | hmv
      · rfl
      · exact (h v (hm v hmv) x y e).elim
      · exact (h u (hm u hmu) y x e.symm).elim
      · exact hi u hmu v hmv x y e

private lemma countShifts {A : Set ℕ} (hp : ∀ a ∈ A, a > 0)
    (s : Finset ℕ) (m : ℕ) (hm : ∀ t ∈ s, t ≤ m)
    (hi : ∀ t ∈ s, ∀ u ∈ s, ∀ x y : A, t + x.val = u + y.val → t = u)
    (x : ℝ) (n : ℕ) (hn : (n : ℕ∞) = Set.encard {a : A | a ≤ x}) :
    s.card * n ≤ ⌊x⌋₊ + m := by
  let f : ℕ × A → ℕ := fun p => p.1 + p.2.val
  let D : Set (ℕ × A) := (s : Set ℕ) ×ˢ {a : A | a ≤ x}
  have hmap : MapsTo f D (↑(Finset.Icc 1 (⌊x⌋₊ + m)) : Set ℕ) := by
    rintro ⟨t, a⟩ ⟨ht, ha⟩
    have h₁ := hp a.val a.property
    have h₂ : a.val ≤ ⌊x⌋₊ := Nat.le_floor ha
    have h₃ := hm t ht
    exact Finset.mem_Icc.mpr (show 1 ≤ t + a.val ∧ t + a.val ≤ ⌊x⌋₊ + m by omega)
  have hinj : InjOn f D := by
    rintro ⟨t, a⟩ ht ⟨u, c⟩ hu e
    have he := hi t ht.1 u hu.1 a c e
    subst u
    exact Prod.ext rfl (Subtype.ext (Nat.add_left_cancel e))
  have h := Set.encard_le_encard_of_injOn hmap hinj
  unfold D at h
  rw [Set.encard_prod, ← hn, Set.encard_coe_eq_coe_finsetCard,
    Set.encard_coe_eq_coe_finsetCard, Nat.card_Icc, Nat.add_sub_cancel, ← ENat.coe_mul] at h
  exact ENat.coe_le_coe.mp h

end

open Nat Topology Filter

theorem putnam_2004_b6 (A B : Set ℕ)
  (N : ℝ → ℕ)
  (b : ℕ → ℕ)
  (Anempty : A.Nonempty)
  (Apos : ∀ a ∈ A, a > 0)
  (hN : ∀ x : ℝ, N x = Set.encard {a : A | a ≤ x})
  (hB : B = {b' > 0 | ∃ a ∈ A, ∃ a' ∈ A, b' = a - a'})
  (hbB : Set.range b = B ∧ ∀ i : ℕ, b i < b (i + 1)) :
  (∀ r : ℕ, ∃ i : ℕ, (b (i + 1) - b i) ≥ r) → Tendsto (fun x => N x / x) atTop (𝓝 0) := by
  intro gaps
  have mono := strictMono_nat_of_lt_succ hbB.2
  have step (m : ℕ) : ∃ t > m, ∀ u ≤ m, ∀ x y : A, t + x.val ≠ u + y.val := by
    obtain ⟨i, hi⟩ := gaps (m + 2)
    refine ⟨b i + m + 1, by omega, ?_⟩
    intro u hu x y he
    have hd : y.val - x.val ∈ B := by
      rw [hB]
      exact ⟨by omega, y.val, y.property, x.val, x.property, rfl⟩
    rw [← hbB.1] at hd
    obtain ⟨j, hj⟩ := hd
    rcases le_or_gt j i with h | h
    · have := mono.monotone h
      omega
    · have := mono.monotone (show i + 1 ≤ j from h)
      omega
  apply Metric.tendsto_nhds.mpr
  intro ε hε
  obtain ⟨k, hk⟩ := exists_nat_gt (2 / ε)
  obtain ⟨s, m, hs, hm, hi⟩ := manyShifts A Anempty step k
  filter_upwards [eventually_ge_atTop (m : ℝ), eventually_gt_atTop (0 : ℝ)] with x hm' hx
  have hc := countShifts Apos s m hm hi x (N x) (hN x)
  rw [hs] at hc
  have hcr : ((k : ℝ) + 1) * N x ≤ (⌊x⌋₊ : ℝ) + m := by exact_mod_cast hc
  have hu : 2 < ((k : ℝ) + 1) * ε := by linarith [(div_lt_iff₀ hε).mp hk]
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity)]
  apply (div_lt_iff₀ hx).mpr
  apply lt_of_mul_lt_mul_left _ (show 0 ≤ (k : ℝ) + 1 by positivity)
  linarith [Nat.floor_le hx.le, mul_lt_mul_of_pos_right hu hx]
