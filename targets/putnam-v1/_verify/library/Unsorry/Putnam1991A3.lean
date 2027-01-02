import Mathlib

section

open Polynomial

-- At the first midpoint the two nearest terms in the logarithmic derivative cancel.
private lemma firstMidpoint {p : ℝ[X]} {S : Finset ℝ}
    (hroots : ∀ x ∈ S, p.eval x = 0) (hcard : (S.card : WithBot ℕ) = p.degree)
    {a b : ℝ} (ha : a ∈ S) (hb : b ∈ S) (hab : a < b)
    (hrest : ∀ z ∈ S, z ≠ a → b ≤ z) :
    p.derivative.eval ((a + b) / 2) = 0 ↔ S.card = 2 := by
  have hp : p ≠ 0 := by
    rintro rfl
    simp at hcard
  have hr := roots_eq_of_degree_eq_card hroots hcard
  have hs : p.Splits := by
    rw [splits_iff_card_roots, hr, Finset.card_val]
    exact (natDegree_eq_of_degree_eq_some hcard.symm).symm
  let m := (a + b) / 2
  have hne : p.eval m ≠ 0 := by
    intro he
    have hm := (mem_roots hp).mpr he
    rw [hr, Finset.mem_val] at hm
    have := hrest m hm (by unfold m; linarith)
    unfold m at this
    linarith
  let f (z : ℝ) := 1 / (m - z)
  have he : p.derivative.eval m / p.eval m = ∑ z ∈ S, f z := by
    rw [hs.eval_derivative_div_eval_of_ne_zero hne, hr]
    rfl
  have hcancel : f a + f b = 0 := by
    unfold f
    rw [show m - b = -(m - a) by unfold m; ring, div_neg, add_neg_cancel]
  let T := (S.erase a).erase b
  have hba := Finset.mem_erase.mpr ⟨hab.ne', hb⟩
  have hc : T.card = S.card - 1 - 1 := by
    unfold T
    rw [Finset.card_erase_of_mem hba, Finset.card_erase_of_mem ha]
  have hs2 := Finset.card_pos.mpr (show (S.erase a).Nonempty from ⟨b, hba⟩)
  rw [Finset.card_erase_of_mem ha] at hs2
  have ht : p.derivative.eval m / p.eval m = ∑ z ∈ T, f z := by
    rw [he, ← Finset.add_sum_erase _ f ha, ← Finset.add_sum_erase _ f hba,
      ← add_assoc, hcancel, zero_add]
  change p.derivative.eval m = 0 ↔ _
  have hd : p.derivative.eval m / p.eval m = 0 ↔ p.derivative.eval m = 0 := by
    simp [div_eq_zero_iff, hne]
  rw [← hd, ht]
  constructor
  · intro hz
    by_contra h
    have neg : ∑ z ∈ T, f z < 0 := by
      refine Finset.sum_neg (fun z hz => ?_) (Finset.card_pos.mp (by omega))
      obtain ⟨_, hz'⟩ := Finset.mem_erase.mp hz
      obtain ⟨hza, hzS⟩ := Finset.mem_erase.mp hz'
      exact div_neg_of_pos_of_neg one_pos (by unfold m; linarith [hrest z hzS hza])
    exact neg.ne hz
  · intro h
    rw [Finset.card_eq_zero.mp (show T.card = 0 by omega), Finset.sum_empty]

end

open Filter Topology
abbrev putnam_1991_a3_solution : Set (Polynomial ℝ) := {p : Polynomial ℝ | p.degree = 2 ∧ (∃ r1 r2 : ℝ, r1 ≠ r2 ∧ p.eval r1 = 0 ∧ p.eval r2 = 0)}

theorem putnam_1991_a3 (p : Polynomial ℝ)
  (n : ℕ)
  (hn : n = p.degree)
  (hge : n ≥ 2) :
  p ∈ putnam_1991_a3_solution ↔
    (∃ r : ℕ → ℝ, (∀ i : Fin (n - 1), r i < r (i + 1)) ∧
    (∀ i : Fin n, p.eval (r i) = 0) ∧
    (∀ i : Fin (n - 1), (Polynomial.derivative p).eval ((r i + r (i + 1)) / 2) = 0)) := by
  classical
  constructor
  · rintro ⟨hd, a, b, hab, ha, hb⟩
    have hn' : n = 2 := by
      exact_mod_cast hn.trans hd
    subst n
    obtain ⟨u, v, huv, hu, hv⟩ : ∃ u v, u < v ∧ p.eval u = 0 ∧ p.eval v = 0 := by
      rcases lt_or_gt_of_ne hab with h | h
      · exact ⟨a, b, h, ha, hb⟩
      · exact ⟨b, a, h, hb, ha⟩
    have card : ({u, v} : Finset ℝ).card = 2 := by simp [huv.ne]
    have crit := (firstMidpoint (p := p) (S := {u, v})
      (by simp [hu, hv]) (by rw [card, hd]; rfl)
      (by simp) (by simp) huv (by simp)).mpr card
    refine ⟨fun i => if i = 0 then u else v, ?_, ?_, ?_⟩
    · intro i
      fin_cases i
      exact huv
    · intro i
      fin_cases i
      · exact hu
      · exact hv
    · intro i
      fin_cases i
      exact crit
  · rintro ⟨r, hr, hroot, hmid⟩
    obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (show n ≠ 0 by omega)
    have hm : StrictMono (fun i : Fin (m + 1) => r i) :=
      Fin.strictMono_iff_lt_succ.mpr hr
    let S := Finset.univ.image (fun i : Fin (m + 1) => r i)
    have hc : S.card = m + 1 := by
      simp [S, Finset.card_image_of_injective _ hm.injective]
    have hS : ∀ z ∈ S, p.eval z = 0 := by
      intro z hz
      obtain ⟨i, _, rfl⟩ := Finset.mem_image.mp hz
      exact hroot i
    have hab : r 0 < r 1 := hr ⟨0, by omega⟩
    have hmem (i : ℕ) (hi : i < m + 1) : r i ∈ S :=
      Finset.mem_image.mpr ⟨⟨i, hi⟩, Finset.mem_univ _, rfl⟩
    have hrest : ∀ z ∈ S, z ≠ r 0 → r 1 ≤ z := by
      intro z hz hne
      obtain ⟨i, _, rfl⟩ := Finset.mem_image.mp hz
      have hi : i.val ≠ 0 := fun h => hne (congrArg r h)
      exact hm.monotone (show (⟨1, by omega⟩ : Fin (m + 1)) ≤ i from
        Fin.le_def.mpr (by simp; omega))
    have h2 := (firstMidpoint hS (by rw [hc]; exact hn) (hmem 0 (by omega))
      (hmem 1 (by omega)) hab hrest).mp (hmid ⟨0, by omega⟩)
    exact ⟨by rw [← hn, show m.succ = 2 by omega]; rfl, r 0, r 1, hab.ne, hS _ (hmem _ (by omega)),
      hS _ (hmem _ (by omega))⟩
