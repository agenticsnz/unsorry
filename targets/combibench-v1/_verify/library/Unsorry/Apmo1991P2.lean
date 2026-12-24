import Mathlib

set_option maxRecDepth 16384

/-!
# APMO 1991, Problem 2

`k` pairwise distinct points in the plane determine at least `2k - 3` distinct
midpoints of pairs of distinct points; here `k = 997`, so at least `1991`.

Strategy: pick the lexicographic extremes `am` (minimum) and `aM` (maximum) of
the point set via a two-step min/max (first by `x`, then by `y` among equal `x`).
The `k - 1` midpoints `(am, a)`, `a ≠ am`, and the `k - 1` midpoints `(b, aM)`,
`b ≠ aM`, are midpoints of distinct pairs; their intersection is exactly the
single midpoint `(am, aM)`. Hence at least `2(k-1) - 1 = 2k - 3` midpoints.
-/

open Finset Function

namespace Unsorry

noncomputable def red_points {k} (points : Fin k → ℝ × ℝ) : Finset (ℝ × ℝ) :=
  (((Finset.univ (α := Fin k × Fin k)) \ (Finset.univ).image (fun i => (i, i))).image
    (fun x => midpoint ℝ (points x.1) (points x.2)))

namespace Apmo1991P2

/-- A pair with distinct components is not in the image of the diagonal. -/
lemma not_mem_diag_image {k : ℕ} {i j : Fin k} (h : i ≠ j) :
    (i, j) ∉ (Finset.univ (α := Fin k)).image (fun i => (i, i)) := by
  intro hm
  simp only [Finset.mem_image] at hm
  obtain ⟨y, -, hy⟩ := hm
  rw [Prod.mk.injEq] at hy
  exact h (hy.2.symm.trans hy.1).symm

/-- Midpoint of indices `i ≠ j` is a red point. -/
lemma mem_red_points {k : ℕ} (points : Fin k → ℝ × ℝ) {i j : Fin k} (h : i ≠ j) :
    midpoint ℝ (points i) (points j) ∈ red_points points := by
  refine Finset.mem_image.mpr ⟨(i, j), ?_, rfl⟩
  rw [Finset.mem_sdiff]
  exact ⟨Finset.mem_univ _, not_mem_diag_image h⟩

/-- Equality of midpoints in coordinates. -/
lemma midpt_eq_coord {a b c d : ℝ × ℝ} :
    midpoint ℝ a b = midpoint ℝ c d ↔ a.1 - c.1 = d.1 - b.1 ∧ a.2 - c.2 = d.2 - b.2 := by
  rw [midpoint_eq_midpoint_iff_vsub_eq_vsub]
  constructor
  · intro h
    exact ⟨congrArg Prod.fst h, congrArg Prod.snd h⟩
  · intro h
    exact Prod.ext h.1 h.2

/-- Key coordinate step: coincidence of midpoints `(am, a)` and `(b, aM)` under
the coordinate bounds of the two extremes forces `a = aM` and `b = am`. -/
lemma key_coords {S : Finset (ℝ × ℝ)} {am aM a b : ℝ × ℝ}
    (hx1 : ∀ t ∈ S, am.1 ≤ t.1) (hx2 : ∀ t ∈ S, t.1 ≤ aM.1)
    (hy1 : ∀ t ∈ S, am.1 = t.1 → am.2 ≤ t.2)
    (hy2 : ∀ t ∈ S, t.1 = aM.1 → t.2 ≤ aM.2)
    (ha : a ∈ S) (hb : b ∈ S)
    (h : midpoint ℝ am a = midpoint ℝ b aM) :
    a = aM ∧ b = am := by
  rw [midpt_eq_coord] at h
  obtain ⟨hx, hy⟩ := h
  have hax : a.1 = aM.1 := by
    have h1 : am.1 ≤ b.1 := hx1 b hb
    have h2 : a.1 ≤ aM.1 := hx2 a ha
    linarith
  have hbx : b.1 = am.1 := by
    have h1 : am.1 ≤ b.1 := hx1 b hb
    linarith
  have hay : a.2 = aM.2 := by
    have h3 : a.2 ≤ aM.2 := hy2 a ha hax
    have h4 : am.2 ≤ b.2 := hy1 b hb hbx.symm
    linarith
  have hby : b.2 = am.2 := by
    linarith
  exact ⟨Prod.ext hax hay, Prod.ext hbx hby⟩

/-- Existence of two distinct extremal points with coordinate bounds. -/
lemma exists_extremal {S : Finset (ℝ × ℝ)} (hs : 2 ≤ S.card) :
    ∃ am aM : ℝ × ℝ, am ∈ S ∧ aM ∈ S ∧
      (∀ t ∈ S, am.1 ≤ t.1) ∧ (∀ t ∈ S, t.1 ≤ aM.1) ∧
      (∀ t ∈ S, am.1 = t.1 → am.2 ≤ t.2) ∧
      (∀ t ∈ S, t.1 = aM.1 → t.2 ≤ aM.2) ∧ am ≠ aM := by
  rcases S.eq_empty_or_nonempty with h0 | hne
  · rw [h0, Finset.card_empty] at hs
    omega
  obtain ⟨p, hp, hpx⟩ := exists_min_image S (fun t => t.1) hne
  obtain ⟨am, hamf, hamy⟩ :=
    exists_min_image (S.filter (fun t => t.1 = p.1)) (fun t => t.2)
      ⟨p, Finset.mem_filter.mpr ⟨hp, rfl⟩⟩
  obtain ⟨q, hq, hqx⟩ := exists_max_image S (fun t => t.1) hne
  obtain ⟨aM, haMf, haMy⟩ :=
    exists_max_image (S.filter (fun t => t.1 = q.1)) (fun t => t.2)
      ⟨q, Finset.mem_filter.mpr ⟨hq, rfl⟩⟩
  have hamp : am.1 = p.1 := (Finset.mem_filter.mp hamf).2
  have haMq : aM.1 = q.1 := (Finset.mem_filter.mp haMf).2
  have hamS : am ∈ S := (Finset.mem_filter.mp hamf).1
  have haMS : aM ∈ S := (Finset.mem_filter.mp haMf).1
  refine ⟨am, aM, hamS, haMS, ?_, ?_, ?_, ?_, ?_⟩
  · intro t ht
    rw [hamp]
    exact hpx t ht
  · intro t ht
    rw [haMq]
    exact hqx t ht
  · intro t ht heq
    exact hamy t (Finset.mem_filter.mpr ⟨ht, heq.symm.trans hamp⟩)
  · intro t ht heq
    exact haMy t (Finset.mem_filter.mpr ⟨ht, heq.trans haMq⟩)
  · intro heq
    have hcard : 1 ≤ (S.erase am).card := by
      rw [Finset.card_erase_of_mem hamS]
      omega
    rcases (S.erase am).eq_empty_or_nonempty with h0 | hte
    · rw [h0, Finset.card_empty] at hcard
      omega
    obtain ⟨t, ht⟩ := hte
    obtain ⟨htS, htm⟩ := Finset.mem_erase.mp ht
    have h1' : am.1 ≤ t.1 := by rw [hamp]; exact hpx t htm
    have hxy : t.1 ≤ am.1 := by rw [heq, haMq]; exact hqx t htm
    have hxeq : t.1 = am.1 := le_antisymm hxy h1'
    have hay : am.2 ≤ t.2 := hamy t (Finset.mem_filter.mpr ⟨htm, hxeq.trans hamp⟩)
    have htx : t.1 = aM.1 := hxeq.trans (congrArg Prod.fst heq)
    have htq : t.1 = q.1 := htx.trans haMq
    have hay2 : t.2 ≤ aM.2 := haMy t (Finset.mem_filter.mpr ⟨htm, htq⟩)
    have hty : t.2 = am.2 := le_antisymm (le_trans hay2 (le_of_eq (congrArg Prod.snd heq).symm)) hay
    exact htS (Prod.ext hxeq hty)

end Apmo1991P2

/-- APMO 1991 Problem 2: `997` pairwise distinct points determine at least
`1991` distinct midpoints of pairs of distinct points. -/
theorem apmo_1991_p2 (points : Fin 997 → ℝ × ℝ) (hpoints : Function.Injective points) :
    (red_points points).card ≥ 1991 := by
  set Sv : Finset (ℝ × ℝ) := Finset.univ.image points with hSv
  have hScard : Sv.card = 997 := by
    rw [hSv, Finset.card_image_of_injective _ hpoints]
    simp
  have hSne : Sv.Nonempty := ⟨points 0, Finset.mem_image.mpr ⟨0, Finset.mem_univ _, rfl⟩⟩
  obtain ⟨am, aM, hamS, haMS, hx1, hx2, hy1, hy2, hne⟩ :=
    Apmo1991P2.exists_extremal (S := Sv) (by omega)
  set Ap := (Sv.erase am).image (fun a => midpoint ℝ am a) with hAp
  set Bp := (Sv.erase aM).image (fun b => midpoint ℝ b aM) with hBp
  have hApinj : Function.Injective (fun a : ℝ × ℝ => midpoint ℝ am a) := by
    intro a a' h
    rw [Apmo1991P2.midpt_eq_coord] at h
    exact Prod.ext (by linarith [h.1]) (by linarith [h.2])
  have hBpinj : Function.Injective (fun b : ℝ × ℝ => midpoint ℝ b aM) := by
    intro b b' h
    rw [Apmo1991P2.midpt_eq_coord] at h
    exact Prod.ext (by linarith [h.1]) (by linarith [h.2])
  have hApcard : Ap.card = 996 := by
    rw [hAp, Finset.card_image_of_injective _ hApinj, Finset.card_erase_of_mem hamS, hScard]
  have hBpcard : Bp.card = 996 := by
    rw [hBp, Finset.card_image_of_injective _ hBpinj, Finset.card_erase_of_mem haMS, hScard]
  have hAp_sub : Ap ⊆ red_points points := by
    rw [hAp, Finset.image_subset_iff]
    intro a hae
    obtain ⟨hane, haS⟩ := Finset.mem_erase.mp hae
    obtain ⟨i, -, hi⟩ := Finset.mem_image.mp haS
    obtain ⟨i₀, -, hi₀⟩ := Finset.mem_image.mp hamS
    have hii : i ≠ i₀ := by
      intro he
      rw [he] at hi
      exact hane (hi₀.symm.trans hi).symm
    rw [← hi₀, ← hi]
    exact Apmo1991P2.mem_red_points points hii.symm
  have hBp_sub : Bp ⊆ red_points points := by
    rw [hBp, Finset.image_subset_iff]
    intro b hbe
    obtain ⟨hbne, hbS⟩ := Finset.mem_erase.mp hbe
    obtain ⟨j, -, hj⟩ := Finset.mem_image.mp hbS
    obtain ⟨j₀, -, hj₀⟩ := Finset.mem_image.mp haMS
    have hjj : j ≠ j₀ := by
      intro he
      rw [he] at hj
      exact hbne (hj.symm.trans hj₀)
    rw [← hj₀, ← hj]
    exact Apmo1991P2.mem_red_points points hjj
  have hint : Ap ∩ Bp = {midpoint ℝ am aM} := by
    ext m
    rw [Finset.mem_inter, Finset.mem_singleton]
    constructor
    · intro hpair
      obtain ⟨hain, hbin⟩ := hpair
      rw [hAp, Finset.mem_image] at hain
      rw [hBp, Finset.mem_image] at hbin
      obtain ⟨a, hae, hme1⟩ := hain
      obtain ⟨b, hbe, hme2⟩ := hbin
      subst hme1
      obtain ⟨hane, haS⟩ := Finset.mem_erase.mp hae
      obtain ⟨hbne, hbS⟩ := Finset.mem_erase.mp hbe
      obtain ⟨h1, h2⟩ := Apmo1991P2.key_coords hx1 hx2 hy1 hy2 haS hbS hme2.symm
      rw [h1]
    · intro hmeq
      rw [hmeq]
      exact ⟨Finset.mem_image.mpr ⟨aM, Finset.mem_erase.mpr ⟨hne.symm, haMS⟩, rfl⟩,
             Finset.mem_image.mpr ⟨am, Finset.mem_erase.mpr ⟨hne, hamS⟩, rfl⟩⟩
  have hint1 : (Ap ∩ Bp).card = 1 := by rw [hint]; simp
  have hunion : (Ap ∪ Bp).card = 1991 := by
    have hc := Finset.card_union_add_card_inter Ap Bp
    rw [hApcard, hBpcard, hint1] at hc
    omega
  have hsub : Ap ∪ Bp ⊆ red_points points := by
    intro m hm
    cases Finset.mem_union.mp hm with
    | inl h => exact hAp_sub h
    | inr h => exact hBp_sub h
  calc 1991 = (Ap ∪ Bp).card := hunion.symm
    _ ≤ (red_points points).card := Finset.card_le_card hsub
