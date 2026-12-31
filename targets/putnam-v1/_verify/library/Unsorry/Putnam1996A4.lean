import Mathlib

open Function

theorem putnam_1996_a4 (A : Type*)
[Finite A]
(S : Set (A × A × A))
(hSdistinct : ∀ a b c : A, ⟨a, b, c⟩ ∈ S → a ≠ b ∧ b ≠ c ∧ a ≠ c)
(hS1 : ∀ a b c : A, [a,b,c].Pairwise (· ≠ ·) → (⟨a, b, c⟩ ∈ S ↔ ⟨b, c, a⟩ ∈ S))
(hS2 : ∀ a b c : A, [a,b,c].Pairwise (· ≠ ·) → (⟨a, b, c⟩ ∈ S ↔ ⟨c, b, a⟩ ∉ S))
(hS3 : ∀ a b c d : A, [a,b,c,d].Pairwise (· ≠ ·) → ((⟨a, b, c⟩ ∈ S ∧ ⟨c, d, a⟩ ∈ S) ↔ (⟨b,c,d⟩ ∈ S ∧ ⟨d,a,b⟩ ∈ S)))
: ∃ g : A → ℝ, Injective g ∧ (∀ a b c : A, g a < g b ∧ g b < g c → ⟨a,b,c⟩ ∈ S) := by
  classical
  cases isEmpty_or_nonempty A with
  | inl he => exact ⟨fun _ => 0, fun a => isEmptyElim a, fun a => isEmptyElim a⟩
  | inr hne =>
    obtain ⟨z⟩ := hne
    letI := Fintype.ofFinite A
    -- Cut the cyclic order at z and put z first.
    let R (a b : A) := (a = z ∧ b ≠ z) ∨ (z,a,b) ∈ S
    have rotate {a b c : A} (h : (a,b,c) ∈ S) : (b,c,a) ∈ S := by
      obtain ⟨hab,hbc,hac⟩ := hSdistinct a b c h
      exact (hS1 a b c (by simp [hab,hbc,hac])).mp h
    have irrefl (a : A) : ¬R a a := by
      rintro (⟨rfl,hh⟩ | hh)
      · exact hh rfl
      · exact (hSdistinct _ _ _ hh).2.1 rfl
    have both (a b : A) (hne : a ≠ b) : R a b ↔ ¬R b a := by
      by_cases ha : a = z
      · subst a
        have h0 : (z,b,z) ∉ S := fun h => (hSdistinct _ _ _ h).2.2 rfl
        simp [R, hne.symm, h0]
      by_cases hb : b = z
      · subst b
        have h0 : (z,a,z) ∉ S := fun h => (hSdistinct _ _ _ h).2.2 rfl
        simp [R, ha, h0]
      have h := hS2 z a b (by simp [Ne.symm ha,Ne.symm hb,hne])
      have rot : (b,a,z) ∈ S ↔ (z,b,a) ∈ S :=
        ⟨fun h => rotate (rotate h), rotate⟩
      simpa [R,ha,hb,rot] using h
    have chain {a b c : A} (u : R a b) (v : R b c) : R a c ∧ (a,b,c) ∈ S := by
      have hab : a ≠ b := by rintro rfl; exact irrefl _ u
      have hac : a ≠ c := by rintro rfl; exact (both a b hab).mp u v
      have hb : b ≠ z := by
        rcases u with h | h
        · exact h.2
        · exact (hSdistinct _ _ _ h).2.2.symm
      have hbc := v.resolve_left (fun h => hb h.1)
      obtain ⟨hzb,hb'c,hzc⟩ := hSdistinct _ _ _ hbc
      rcases u with ⟨rfl,_⟩ | h
      · exact ⟨Or.inl ⟨rfl,hzc.symm⟩,hbc⟩
      have hza := (hSdistinct _ _ _ h).1
      have hs := (hS3 z a b c (by simp [hza,hzb,hzc,hab,hac,hb'c])).mp ⟨h,rotate hbc⟩
      exact ⟨Or.inr (rotate hs.2),hs.1⟩
    let pred (a : A) := Finset.univ.filter fun b => R b a
    let g (a : A) : ℝ := (pred a).card
    have gt {a b : A} (h : R a b) : g a < g b := by
      have sub : pred a ⊂ pred b := by
        constructor
        · intro c hc
          exact Finset.mem_filter.mpr ⟨Finset.mem_univ _, (chain (Finset.mem_filter.mp hc).2 h).1⟩
        · intro he
          have ha : a ∈ pred b := Finset.mem_filter.mpr ⟨Finset.mem_univ _,h⟩
          exact irrefl _ (Finset.mem_filter.mp (he ha)).2
      unfold g
      exact_mod_cast Finset.card_lt_card sub
    have back {a b : A} (h : g a < g b) : R a b :=
      (both a b (ne_of_apply_ne g h.ne)).mpr fun rev => (gt rev).not_ge h.le
    refine ⟨g, ?_, fun _ _ _ h => (chain (back h.1) (back h.2)).2⟩
    intro a b he
    by_contra hne
    by_cases h : R b a
    · exact (gt h).ne he.symm
    · exact (gt ((both a b hne).mpr h)).ne he
