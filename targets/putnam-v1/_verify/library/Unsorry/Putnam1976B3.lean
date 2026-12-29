import Mathlib

open Polynomial Filter Topology ProbabilityTheory MeasureTheory

theorem putnam_1976_b3 (Ω : Type*)
[MeasurableSpace Ω]
(μ : Measure Ω)
[IsProbabilityMeasure μ]
(n : ℕ)
(hn : n ≥ 1)
(a : ℝ)
(ha : 0 ≤ a ∧ a < 1/4)
(u : ℕ → ℝ)
(hu01 : u 0 = 1 ∧ u 1 = 1 - a)
(huk : ∀ k ≥ 1, u (k + 1) = u k - a * (u (k-1)))
(hupos : ∀ k : ℕ, u k > 0)
(events : Fin n → Set Ω)
(heventsmeas : ∀ i : Fin n, MeasurableSet (events i))
(heventsprob : ∀ i : Fin n, μ (events i) ≥ ENNReal.ofReal (1 - a))
(heventsindep : ∀ i : Fin n,
  ProbabilityTheory.Indep (MeasurableSpace.generateFrom {events i})
    (MeasurableSpace.generateFrom (Set.image events {j : Fin n | (j : ℤ) < (i : ℤ) - 1})) μ)
: μ (⋂ i : Fin n, events i) ≥ ENNReal.ofReal (u n) := by
  let A (k : ℕ) := ⋂ j : Fin n, ⋂ (_ : j.val < k), events j
  let p (k : ℕ) := μ.real (A k)
  have mem (x : Ω) (k : ℕ) : x ∈ A k ↔ ∀ j : Fin n, j.val < k → x ∈ events j := by
    simp only [A, Set.mem_iInter]
  have hp0 : p 0 = 1 := by
    simp [p, A]
  have prob (i : Fin n) : 1 - a ≤ μ.real (events i) :=
    (ENNReal.ofReal_le_iff_le_toReal (measure_ne_top μ _)).mp (heventsprob i)
  have hp1 : 1 - a ≤ p 1 := by
    let i : Fin n := ⟨0, hn⟩
    refine (prob i).trans (measureReal_mono ?_)
    intro x hx
    refine (mem x 1).mpr fun j hj => ?_
    have heq : j = i := Fin.ext (by change j.val = 0; omega)
    rwa [heq]
  have step (k : ℕ) (hk : k + 2 ≤ n) : p (k + 1) ≤ p (k + 2) + a * p k := by
    let i : Fin n := ⟨k + 1, hk⟩
    have hi : i.val = k + 1 := rfl
    have ind : IndepSet (events i)ᶜ (A k) μ := by
      apply (heventsindep i).indepSet_of_measurableSet
      · exact (MeasurableSpace.measurableSet_generateFrom (Set.mem_singleton _)).compl
      · refine MeasurableSet.iInter fun j => MeasurableSet.iInter fun hj => ?_
        apply MeasurableSpace.measurableSet_generateFrom
        exact ⟨j, show (j.val : ℤ) < (i.val : ℤ) - 1 by omega, rfl⟩
    have sub : A (k + 1) ⊆ A (k + 2) ∪ ((events i)ᶜ ∩ A k) := by
      intro x hx
      have h := (mem x _).mp hx
      by_cases he : x ∈ events i
      · left
        refine (mem x _).mpr fun j hj => ?_
        by_cases hij : j = i
        · rwa [hij]
        · have hne := mt Fin.ext hij
          exact h j (by omega)
      · exact Or.inr ⟨he, (mem x _).mpr fun j hj => h j (by omega)⟩
    refine (measureReal_mono sub).trans ((measureReal_union_le _ _).trans ?_)
    apply add_le_add le_rfl
    rw [measureReal_def, ind.measure_inter_eq_mul, ENNReal.toReal_mul]
    apply mul_le_mul_of_nonneg_right _ ENNReal.toReal_nonneg
    change μ.real (events i)ᶜ ≤ a
    rw [probReal_compl_eq_one_sub (heventsmeas i)]
    linarith [prob i]
  have ratio (k : ℕ) (hk : k + 1 ≤ n) :
      u (k + 1) * p k ≤ p (k + 1) * u k := by
    induction k with
    | zero => simpa [hu01.1, hu01.2, hp0] using hp1
    | succ k ih =>
      rw [huk (k + 1) (by omega), Nat.add_sub_cancel]
      have hu := hupos (k + 1)
      have ha0 := ha.1
      linear_combination u (k + 1) * step k hk + a * ih (by omega)
  have bound (k : ℕ) (hk : k ≤ n) : u k ≤ p k := by
    induction k with
    | zero => simp [hu01.1, hp0]
    | succ k ih =>
      apply le_of_mul_le_mul_right _ (hupos k)
      exact (mul_le_mul_of_nonneg_left (ih (by omega)) (hupos _).le).trans (ratio k hk)
  have hA : A n = ⋂ i : Fin n, events i := by
    ext x
    rw [mem, Set.mem_iInter]
    exact ⟨fun h j => h j j.isLt, fun h j _ => h j⟩
  apply (ENNReal.ofReal_le_iff_le_toReal (measure_ne_top μ _)).mpr
  rw [← hA]
  exact bound n le_rfl
