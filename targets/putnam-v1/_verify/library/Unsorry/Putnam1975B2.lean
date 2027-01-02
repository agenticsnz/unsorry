import Mathlib

open Polynomial Real Complex Matrix Filter Topology

private lemma signed_sum_flip {V : Type*} [AddCommGroup V] [Module ℝ V]
    (s : Finset ℕ) {i : ℕ} (hi : i ∈ s) (f g : ℕ → ℝ) (v : ℕ → V)
    (he : g i = -f i) (ho : ∀ j, j ≠ i → g j = f j) :
    ∑ j ∈ s, g j • v j = (∑ j ∈ s, f j • v j) - (2 * f i) • v i := by
  have h : ∑ j ∈ s.erase i, g j • v j = ∑ j ∈ s.erase i, f j • v j := by
    refine Finset.sum_congr rfl fun j hj => ?_
    rw [ho j (Finset.mem_erase.mp hj).1]
  rw [← s.sum_erase_add _ hi, ← s.sum_erase_add (fun j => f j • v j) hi,
    h, he, neg_smul, two_mul, add_smul]
  abel

private lemma normal_lower (v : Fin 3 → ℝ) (hv : ‖v‖ = 1) :
    1 ≤ v ⬝ᵥ v := by
  have h : ∃ j, 1 ≤ ‖v j‖ := by
    by_contra! hc
    have := (pi_norm_lt_iff (by norm_num : (0 : ℝ) < 1)).mpr hc
    linarith
  obtain ⟨j, hj⟩ := h
  rw [Real.norm_eq_abs] at hj
  have hsq := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 1) hj 2
  rw [sq_abs, one_pow, sq] at hsq
  exact hsq.trans (Finset.single_le_sum (f := fun k => v k * v k)
    (fun k _ => mul_self_nonneg _) (Finset.mem_univ j))

private lemma outside_slab (x v : Fin 3 → ℝ) (hv : ‖v‖ = 1) (a b c r : ℝ)
    (hmax : (x - (2 * r) • v) ⬝ᵥ (x - (2 * r) • v) - 2 * (b - 2 * r * c)
      ≤ x ⬝ᵥ x - 2 * b) (hr : 0 < a) (hs : r = a ∨ r = -a) :
    ¬ (c - a < v ⬝ᵥ x ∧ v ⬝ᵥ x < c + a) := by
  simp only [sub_dotProduct, dotProduct_sub, smul_dotProduct, dotProduct_smul,
    smul_eq_mul, dotProduct_comm x v] at hmax
  have h : r ^ 2 ≤ r * (v ⬝ᵥ x - c) := by
    linarith only [hmax, mul_le_mul_of_nonneg_left (normal_lower v hv) (sq_nonneg r)]
  rintro ⟨hl, hu⟩
  rcases hs with rfl | rfl
  · nlinarith only [h, mul_lt_mul_of_pos_left hu hr]
  · nlinarith only [h, mul_lt_mul_of_pos_left hl hr]

theorem putnam_1975_b2 (slab : (Fin 3 → ℝ) → ℝ → ℝ → Set (Fin 3 → ℝ))
(hslab : slab = fun normal offset thickness => {x : Fin 3 → ℝ | offset < normal ⬝ᵥ x ∧ normal ⬝ᵥ x < offset + thickness})
(normals : ℕ → (Fin 3 → ℝ))
(offsets : ℕ → ℝ)
(thicknesses : ℕ → ℝ)
(hnormalsunit : ∀ i : ℕ, ‖normals i‖ = 1)
(hthicknessespos : ∀ i : ℕ, thicknesses i > 0)
(hthicknessesconv : ∃ C : ℝ, Tendsto (fun i : ℕ => ∑ j ∈ Finset.range i, thicknesses j) atTop (𝓝 C))
: Set.univ ≠ ⋃ i : ℕ, slab (normals i) (offsets i) (thicknesses i) := by
  intro cover
  obtain ⟨C, hC⟩ := hthicknessesconv
  have mono : Monotone (fun n => ∑ j ∈ Finset.range n, thicknesses j) := by
    apply monotone_nat_of_le_succ
    intro n
    simpa [Finset.sum_range_succ] using (hthicknessespos n).le
  let U (i : ℕ) := slab (normals i) (offsets i) (thicknesses i)
  have op (i : ℕ) : IsOpen (U i) := by
    have hc : Continuous (fun x : Fin 3 → ℝ => normals i ⬝ᵥ x) :=
      continuous_const.dotProduct continuous_id
    unfold U
    rw [hslab]
    exact (isOpen_lt continuous_const hc).inter (isOpen_lt hc continuous_const)
  obtain ⟨s, hs⟩ := (isCompact_closedBall (0 : Fin 3 → ℝ) C).elim_finite_subcover U op
    (by rw [show (⋃ i, U i) = Set.univ from cover.symm]; exact Set.subset_univ _)
  obtain ⟨N, hN⟩ := s.exists_nat_subset_range
  have bound : ∑ i ∈ s, thicknesses i ≤ C :=
    (Finset.sum_le_sum_of_subset_of_nonneg hN
      (fun i _ _ => (hthicknessespos i).le)).trans (mono.ge_of_tendsto hC N)
  let a (i : ℕ) := thicknesses i / 2
  let c (i : ℕ) := offsets i + a i
  let r (t : Finset ℕ) (i : ℕ) := if i ∈ t then a i else -a i
  let x (t : Finset ℕ) := ∑ j ∈ s, r t j • normals j
  let b (t : Finset ℕ) := ∑ j ∈ s, r t j • c j
  let score (t : Finset ℕ) := x t ⬝ᵥ x t - 2 * b t
  obtain ⟨t, ht, hmax⟩ := s.powerset.exists_max_image score s.powerset_nonempty
  have ha (i : ℕ) : 0 < a i := half_pos (hthicknessespos i)
  have hx : x t ∈ Metric.closedBall (0 : Fin 3 → ℝ) C := by
    rw [Metric.mem_closedBall, dist_zero_right]
    refine (norm_sum_le _ _).trans ((Finset.sum_le_sum ?_).trans bound)
    intro i _
    rw [norm_smul, hnormalsunit, mul_one, Real.norm_eq_abs]
    have he : |r t i| = a i := by
      simp [r, apply_ite abs, abs_of_pos (ha i)]
    rw [he]
    exact half_le_self (hthicknessespos i).le
  obtain ⟨i, hi⟩ := Set.mem_iUnion.mp (hs hx)
  obtain ⟨hi, hsl⟩ := Set.mem_iUnion.mp hi
  have flip : ∃ u ∈ s.powerset, r u i = -r t i ∧ ∀ j, j ≠ i → r u j = r t j := by
    have ht' := Finset.mem_powerset.mp ht
    by_cases hit : i ∈ t
    · refine ⟨t.erase i, Finset.mem_powerset.mpr ((t.erase_subset i).trans ht'), ?_, ?_⟩
      · simp [r, hit]
      · intro j hj
        simp [r, hj]
    · refine ⟨insert i t, Finset.mem_powerset.mpr (Finset.insert_subset hi ht'), ?_, ?_⟩
      · simp [r, hit]
      · intro j hj
        simp [r, hj]
  obtain ⟨u, hu, he, ho⟩ := flip
  have hx' : x u = x t - (2 * r t i) • normals i :=
    signed_sum_flip s hi (r t) (r u) normals he ho
  have hb' : b u = b t - (2 * r t i) • c i :=
    signed_sum_flip s hi (r t) (r u) c he ho
  have hm := hmax u hu
  unfold score at hm
  rw [hx', hb', smul_eq_mul] at hm
  apply outside_slab (x t) (normals i) (hnormalsunit i) (a i) (b t) (c i) (r t i) hm
    (ha i) (by unfold r; split <;> simp)
  unfold U at hsl
  rw [hslab] at hsl
  change offsets i < normals i ⬝ᵥ x t ∧ normals i ⬝ᵥ x t < offsets i + thicknesses i at hsl
  unfold c a
  constructor <;> linarith only [hsl.1, hsl.2]
