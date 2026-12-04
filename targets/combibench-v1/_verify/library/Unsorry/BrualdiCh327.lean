import Mathlib

/-!
Goal `brualdi-ch3-27` (Brualdi, Chapter 3, Exercise 27):
Any pairwise intersecting family of subsets of `{1, ..., n}` (`n ≥ 1`) has size
at most `2 ^ (n - 1)`. Pairing each member `S` with its complement `Sᶜ` yields
two disjoint equinumerous subfamilies of `Set (Set.Icc 1 n)`, so
`2 * |subsets| ≤ 2 ^ n = 2 * 2 ^ (n - 1)`.
-/

theorem brualdi_ch3_27 (n : ℕ) (hn : n ≥ 1)
    (subsets : Set (Set (Set.Icc 1 n)))
    (cond : ∀ S ∈ subsets, ∀ T ∈ subsets, (S ∩ T).Nonempty) :
    ∃ (m : ℕ), m ≤ 2 ^ (n - 1) ∧ Nonempty (Fin m ≃ subsets) := by
  classical
  let α := Set.Icc (1 : ℕ) n
  let F : Finset (Set α) := subsets.toFinset
  let Fc : Finset (Set α) := F.image compl
  have hcard_c : Fc.card = F.card := Finset.card_image_of_injective F compl_injective
  have hdisj : Disjoint F Fc := by
    rw [Finset.disjoint_left]
    intro T hTF hTFc
    rw [Finset.mem_image] at hTFc
    obtain ⟨S, hSF, rfl⟩ := hTFc
    rw [Set.mem_toFinset] at hSF hTF
    obtain ⟨x, hxS, hxSc⟩ := cond S hSF Sᶜ hTF
    exact hxSc hxS
  have hunion : F.card + Fc.card ≤ Fintype.card (Set α) := by
    rw [← Finset.card_union_of_disjoint hdisj]
    exact Finset.card_le_univ _
  have hcard_alpha : Fintype.card α = n := by
    dsimp [α]
    rw [Fintype.card_ofFinset (Finset.Icc 1 n) (fun x => by simp), Nat.card_Icc]
    omega
  have hcard_pow : Fintype.card (Set α) = 2 ^ n := by
    rw [Fintype.card_set, hcard_alpha]
  have hpow : 2 ^ n = 2 * 2 ^ (n - 1) := by
    conv_lhs => rw [show n = (n - 1) + 1 by omega, pow_succ, mul_comm]
  have hm : F.card ≤ 2 ^ (n - 1) := by omega
  refine ⟨F.card, hm, ?_⟩
  have heq : Fintype.card subsets = F.card := by
    rw [Set.toFinset_card]
  exact ⟨(Fintype.equivFinOfCardEq heq).symm⟩
