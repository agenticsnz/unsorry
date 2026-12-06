import Mathlib

private noncomputable def baryA (a b c p : ℝ × ℝ) : ℝ :=
  ((b.1 - p.1) * (c.2 - p.2) - (b.2 - p.2) * (c.1 - p.1)) /
  ((b.1 - a.1) * (c.2 - a.2) - (b.2 - a.2) * (c.1 - a.1))

private lemma det_ne_zero_of_affineIndependent {a b c : ℝ × ℝ}
    (htri : AffineIndependent ℝ ![a, b, c]) :
    (b.1 - a.1) * (c.2 - a.2) - (b.2 - a.2) * (c.1 - a.1) ≠ 0 := by
  intro hdet
  have hli := (affineIndependent_iff_linearIndependent_vsub ℝ ![a, b, c] (0 : Fin 3)).mp htri
  have hv : ¬ LinearIndependent ℝ ![b - a, c - a] := by
    rw [Fintype.not_linearIndependent_iff]
    by_cases hba : b = a
    · refine ⟨![1, 0], ?_, 0, by simp⟩
      simp [Fin.sum_univ_two, hba]
    · by_cases hbx : b.1 - a.1 ≠ 0
      · refine ⟨![-(c.1 - a.1), b.1 - a.1], ?_, 1, by simpa using hbx⟩
        rw [Fin.sum_univ_two]
        ext <;> simp <;> linarith
      · push_neg at hbx
        have hby : b.2 - a.2 ≠ 0 := by
          intro h; apply hba; ext <;> linarith
        refine ⟨![-(c.2 - a.2), b.2 - a.2], ?_, 1, by simpa using hby⟩
        rw [Fin.sum_univ_two]
        ext <;> simp <;> linarith
  apply hv
  rw [Fintype.linearIndependent_iff] at hli ⊢
  intro g hg
  let f : {x : Fin 3 // x ≠ 0} → ℝ := fun x =>
    if x.1 = 1 then g 0 else g 1
  have hf : ∑ x : {x : Fin 3 // x ≠ 0}, f x • (![a, b, c] x.1 -ᵥ ![a, b, c] 0) = 0 := by
    have huniv : (Finset.univ : Finset {x : Fin 3 // x ≠ 0}) =
        {⟨1, by decide⟩, ⟨2, by decide⟩} := by decide
    rw [huniv, Finset.sum_pair (by decide)]
    simpa [f, Fin.sum_univ_two, vsub_eq_sub] using hg
  have hzero := hli f hf
  intro i
  fin_cases i
  · simpa [f] using hzero ⟨1, by decide⟩
  · simpa [f] using hzero ⟨2, by decide⟩

private lemma baryA_affine (a b c p q : ℝ × ℝ) {u v : ℝ} (huv : u + v = 1) :
    baryA a b c (u • p + v • q) = u * baryA a b c p + v * baryA a b c q := by
  simp only [baryA, Prod.smul_fst, Prod.smul_snd, Prod.fst_add, Prod.snd_add, smul_eq_mul]
  rw [← mul_div_assoc, ← mul_div_assoc, ← add_div]
  congr 1
  linear_combination -(b.1 * c.2 - b.2 * c.1) * huv

private lemma baryA_lt_one {a b c p : ℝ × ℝ}
    (htri : AffineIndependent ℝ ![a, b, c])
    (hp : p ∈ convexHull ℝ ({a, b, c} : Set (ℝ × ℝ))) (hap : a ≠ p) :
    baryA a b c p < 1 := by
  have hdet := det_ne_zero_of_affineIndependent htri
  have hconv : Convex ℝ {q : ℝ × ℝ | baryA a b c q ≤ 1} := by
    intro x hx y hy u v hu hv huv
    simp only [Set.mem_setOf_eq] at hx hy ⊢
    rw [baryA_affine a b c x y huv]
    nlinarith
  have hle : baryA a b c p ≤ 1 := by
    refine convexHull_min ?_ hconv hp
    rintro q (rfl | rfl | rfl)
    · simp [baryA, div_self hdet]
    · simp [baryA]
    · simp [baryA]
  refine lt_of_le_of_ne hle fun heq => hap ?_
  have hconvB : Convex ℝ {q : ℝ × ℝ | 0 ≤ baryA b c a q} := by
    intro x hx y hy u v hu hv huv
    simp only [Set.mem_setOf_eq] at hx hy ⊢
    rw [baryA_affine b c a x y huv]
    nlinarith
  have hconvC : Convex ℝ {q : ℝ × ℝ | 0 ≤ baryA c a b q} := by
    intro x hx y hy u v hu hv huv
    simp only [Set.mem_setOf_eq] at hx hy ⊢
    rw [baryA_affine c a b x y huv]
    nlinarith
  have hdetB : (c.1 - b.1) * (a.2 - b.2) - (c.2 - b.2) * (a.1 - b.1) =
      (b.1 - a.1) * (c.2 - a.2) - (b.2 - a.2) * (c.1 - a.1) := by ring
  have hdetC : (a.1 - c.1) * (b.2 - c.2) - (a.2 - c.2) * (b.1 - c.1) =
      (b.1 - a.1) * (c.2 - a.2) - (b.2 - a.2) * (c.1 - a.1) := by ring
  have hp_mem := hp
  have hBnn : 0 ≤ baryA b c a p := by
    refine convexHull_min ?_ hconvB hp_mem
    rintro q (rfl | rfl | rfl)
    · simp [baryA]
    · simp [baryA, hdetB, div_self hdet]
    · simp [baryA]
  have hCnn : 0 ≤ baryA c a b p := by
    refine convexHull_min ?_ hconvC hp_mem
    rintro q (rfl | rfl | rfl)
    · simp [baryA]
    · simp [baryA]
    · simp [baryA, hdetC, div_self hdet]
  have hsum_bary : baryA a b c p + baryA b c a p + baryA c a b p = 1 := by
    simp only [baryA, hdetB, hdetC]
    field_simp [hdet]; ring
  have hB0 : baryA b c a p = 0 := by linarith
  have hC0 : baryA c a b p = 0 := by linarith
  have hnB : (c.1 - p.1) * (a.2 - p.2) - (c.2 - p.2) * (a.1 - p.1) = 0 := by
    simp only [baryA, hdetB, div_eq_zero_iff] at hB0
    exact hB0.resolve_right hdet
  have hnC : (a.1 - p.1) * (b.2 - p.2) - (a.2 - p.2) * (b.1 - p.1) = 0 := by
    simp only [baryA, hdetC, div_eq_zero_iff] at hC0
    exact hC0.resolve_right hdet
  ext
  · have : ((b.1 - a.1) * (c.2 - a.2) - (b.2 - a.2) * (c.1 - a.1)) * (a.1 - p.1) = 0 := by
      linear_combination -(b.1 - a.1) * hnB - (c.1 - a.1) * hnC
    linarith [(mul_eq_zero.mp this).resolve_left hdet]
  · have : ((b.1 - a.1) * (c.2 - a.2) - (b.2 - a.2) * (c.1 - a.1)) * (a.2 - p.2) = 0 := by
      linear_combination -(b.2 - a.2) * hnB - (c.2 - a.2) * hnC
    linarith [(mul_eq_zero.mp this).resolve_left hdet]

theorem vertex_not_mem_hull_interiors (a b c d e : ℝ × ℝ)
    (htri : AffineIndependent ℝ ![a, b, c])
    (hd : d ∈ convexHull ℝ ({a, b, c} : Set (ℝ × ℝ)))
    (he : e ∈ convexHull ℝ ({a, b, c} : Set (ℝ × ℝ)))
    (had : a ≠ d) (hae : a ≠ e) :
    a ∉ convexHull ℝ ({b, d, e} : Set (ℝ × ℝ)) := by
  have hdet := det_ne_zero_of_affineIndependent htri
  have hb_lt : baryA a b c b < 1 := by simp [baryA]
  have hd_lt : baryA a b c d < 1 := baryA_lt_one htri hd had
  have he_lt : baryA a b c e < 1 := baryA_lt_one htri he hae
  let M : ℝ := max (baryA a b c b) (max (baryA a b c d) (baryA a b c e))
  have hM_lt : M < 1 := max_lt hb_lt (max_lt hd_lt he_lt)
  have hconv : Convex ℝ {q : ℝ × ℝ | baryA a b c q ≤ M} := by
    intro x hx y hy u v hu hv huv
    simp only [Set.mem_setOf_eq] at hx hy ⊢
    rw [baryA_affine a b c x y huv]
    nlinarith
  intro ha_mem
  have hle : baryA a b c a ≤ M := by
    refine convexHull_min ?_ hconv ha_mem
    rintro q (rfl | rfl | rfl)
    · simp only [Set.mem_setOf_eq, M]; exact le_max_left _ _
    · simp only [Set.mem_setOf_eq, M]; exact le_trans (le_max_left _ _) (le_max_right _ _)
    · simp only [Set.mem_setOf_eq, M]; exact le_trans (le_max_right _ _) (le_max_right _ _)
  have ha1 : baryA a b c a = 1 := by simp [baryA, div_self hdet]
  linarith
