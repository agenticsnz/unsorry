import Mathlib

/-!
Goal `brualdi-ch10-60` (Brualdi, Chapter 10, Exercise 60):
Every idempotent symmetric Latin square of order `n > 0` has odd order `n`.
Counting occurrences of `0 : ZMod n`: each of the `n` rows contains `0` exactly
once (`n` occurrences total); idempotence yields a unique diagonal occurrence
`(0, 0)`; symmetry pairs off-diagonal occurrences `(i, j) ↔ (j, i)`. Thus
`n = 2 * k + 1` is odd.
-/

structure LatinSquare (n : ℕ) where
  carrier : Matrix (Fin n) (Fin n) (ZMod n)
  pairwise_1 : ∀ i j1 j2, j1 ≠ j2 → carrier i j1 ≠ carrier i j2
  pairwise_2 : ∀ j i1 i2, i1 ≠ i2 → carrier i1 j ≠ carrier i2 j

def IsIdempotent {n : ℕ} (L : LatinSquare n) : Prop :=
  ∀ i, L.carrier i i = i

theorem brualdi_ch10_60 {n : ℕ} (hn : n > 0) (L : LatinSquare n) :
    IsIdempotent L ∧ L.1.IsSymm → Odd n := by
  rintro ⟨hidem, hsymm⟩
  haveI : NeZero n := ⟨hn.ne'⟩
  let S : Finset (Fin n × Fin n) := Finset.univ.filter (fun p => L.carrier p.1 p.2 = 0)
  have hS_card : S.card = n := by
    have hrow : ∀ i : Fin n, (Finset.univ.filter (fun j : Fin n => L.carrier i j = 0)).card = 1 := by
      intro i
      have hinj : Function.Injective (fun j : Fin n => L.carrier i j) := by
        intro j1 j2 heq
        by_contra hne
        exact L.pairwise_1 i j1 j2 hne heq
      have hsurj : Function.Surjective (fun j : Fin n => L.carrier i j) :=
        (Fintype.bijective_iff_injective_and_card _).mpr
          ⟨hinj, by simp [ZMod.card n]⟩ |>.2
      obtain ⟨j0, hj0⟩ := hsurj 0
      have hset : Finset.univ.filter (fun j : Fin n => L.carrier i j = 0) = {j0} := by
        ext j
        simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_singleton]
        exact ⟨fun h => hinj (h.trans hj0.symm), fun h => h ▸ hj0⟩
      rw [hset, Finset.card_singleton]
    have hsum : S.card = ∑ i : Fin n, (Finset.univ.filter (fun j : Fin n => L.carrier i j = 0)).card := by
      simp only [S, Finset.card_filter, Fintype.sum_prod_type]
    simp [hsum, hrow]
  let D : Finset (Fin n × Fin n) := S.filter (fun p => p.1 = p.2)
  let O1 : Finset (Fin n × Fin n) := S.filter (fun p => p.1 < p.2)
  let O2 : Finset (Fin n × Fin n) := S.filter (fun p => p.2 < p.1)
  have hD_card : D.card = 1 := by
    let z : Fin n := ⟨0, hn⟩
    have hDeq : D = {(z, z)} := by
      ext ⟨i, j⟩
      simp only [D, S, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_singleton,
        Prod.mk.injEq]
      constructor
      · rintro ⟨hval, rfl⟩
        rw [hidem i] at hval
        have hnat : i.val % n = 0 := by
          have := (ZMod.natCast_eq_zero_iff i.val n).mp hval
          exact Nat.mod_eq_zero_of_dvd this
        rw [Nat.mod_eq_of_lt i.isLt] at hnat
        have : i = z := Fin.ext hnat
        exact ⟨this, this⟩
      · rintro ⟨rfl, rfl⟩
        exact ⟨by rw [hidem z]; simp [z], rfl⟩
    rw [hDeq, Finset.card_singleton]
  have hO_eq : O2.card = O1.card := by
    have himg : O2 = O1.image Prod.swap := by
      ext ⟨i, j⟩
      simp only [O2, O1, S, Finset.mem_image, Finset.mem_filter, Finset.mem_univ, true_and,
        Prod.exists, Prod.swap_prod_mk, Prod.mk.injEq]
      constructor
      · rintro ⟨hval, hlt⟩
        refine ⟨j, i, ⟨?_, hlt⟩, rfl, rfl⟩
        have hs : L.carrier j i = L.carrier i j := by
          simpa [Matrix.IsSymm, Matrix.transpose_apply] using congrFun (congrFun hsymm i) j
        rw [hs, hval]
      · rintro ⟨a, b, ⟨hval, hlt⟩, rfl, rfl⟩
        have hs : L.carrier b a = L.carrier a b := by
          simpa [Matrix.IsSymm, Matrix.transpose_apply] using congrFun (congrFun hsymm a) b
        exact ⟨by rw [hs, hval], hlt⟩
    rw [himg, Finset.card_image_of_injective _ Prod.swap_injective]
  have hpart : S = D ∪ (O1 ∪ O2) := by
    ext ⟨i, j⟩
    simp only [D, O1, O2, Finset.mem_union, Finset.mem_filter]
    constructor
    · intro h
      rcases lt_trichotomy i j with hlt | heq | hgt
      · exact Or.inr (Or.inl ⟨h, hlt⟩)
      · exact Or.inl ⟨h, heq⟩
      · exact Or.inr (Or.inr ⟨h, hgt⟩)
    · rintro (⟨h, _⟩ | ⟨h, _⟩ | ⟨h, _⟩) <;> exact h
  have hd12 : Disjoint O1 O2 := by
    rw [Finset.disjoint_left]
    intro p h1 h2
    simp only [O1, O2, Finset.mem_filter] at h1 h2
    exact lt_asymm h1.2 h2.2
  have hdD : Disjoint D (O1 ∪ O2) := by
    rw [Finset.disjoint_left]
    intro p hD hO
    simp only [D, O1, O2, Finset.mem_union, Finset.mem_filter] at hD hO
    rcases hO with ⟨_, hlt⟩ | ⟨_, hgt⟩
    · exact ne_of_lt hlt hD.2
    · exact ne_of_gt hgt hD.2
  have htot : n = 2 * O1.card + 1 := by
    have := congrArg Finset.card hpart
    rw [hS_card, Finset.card_union_of_disjoint hdD, Finset.card_union_of_disjoint hd12,
      hD_card, hO_eq] at this
    omega
  exact ⟨O1.card, htot⟩
