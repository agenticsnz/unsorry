import Mathlib

open Finset

/-!
Goal `brualdi-ch2-11` (Brualdi, Chapter 2, Exercise 11):
The number of 3-element subsets of `{1, ..., 20}` containing no two consecutive
integers is `C(18, 3) = 816`. We biject these subsets with ordered triples
`(a, b, c)` satisfying `1 ≤ a`, `a + 2 ≤ b`, `b + 2 ≤ c`, `c ≤ 20`, and evaluate
the resulting nested sum over `Finset.Icc 1 16`.
-/

theorem brualdi_ch2_11 :
    ((Icc (1 : ℕ) 20).powersetCard 3 |>.filter (fun S => ∀ a ∈ S, a - 1 ∉ S ∧ a + 1 ∉ S)).card =
    ((816) : ℕ) := by
  let T : Finset (ℕ × ℕ × ℕ) :=
    (Icc 1 16).biUnion fun a =>
      (Icc (a + 2) 18).biUnion fun b =>
        (Icc (b + 2) 20).image fun c => (a, b, c)
  have hmemT : ∀ a b c, (a, b, c) ∈ T ↔ 1 ≤ a ∧ a + 2 ≤ b ∧ b + 2 ≤ c ∧ c ≤ 20 := by
    intro a b c
    simp only [T, mem_biUnion, mem_image, mem_Icc, Prod.mk.injEq]
    constructor
    · rintro ⟨a', ha', b', hb', c', hc', rfl, rfl, rfl⟩; omega
    · rintro ⟨h1, h2, h3, h4⟩
      exact ⟨a, ⟨h1, by omega⟩, b, ⟨h2, by omega⟩, c, ⟨h3, h4⟩, rfl, rfl, rfl⟩
  have hbij :
      ((Icc (1 : ℕ) 20).powersetCard 3 |>.filter
        (fun S => ∀ a ∈ S, a - 1 ∉ S ∧ a + 1 ∉ S)).card = T.card := by
    symm
    refine Finset.card_bij (fun p _ => ({p.1, p.2.1, p.2.2} : Finset ℕ)) ?_ ?_ ?_
    · rintro ⟨a, b, c⟩ hp
      obtain ⟨h1, h2, h3, h4⟩ := (hmemT a b c).mp hp
      rw [mem_filter, mem_powersetCard]
      refine ⟨⟨?_, ?_⟩, ?_⟩
      · intro x hx
        simp only [mem_insert, mem_singleton] at hx
        rw [mem_Icc]; omega
      · rw [card_insert_of_notMem, card_insert_of_notMem, card_singleton]
        · simp; omega
        · simp; omega
      · intro x hx
        simp only [mem_insert, mem_singleton] at hx ⊢
        omega
    · rintro ⟨a₁, b₁, c₁⟩ hp₁ ⟨a₂, b₂, c₂⟩ hp₂ heq
      obtain ⟨h1, h2, h3, h4⟩ := (hmemT a₁ b₁ c₁).mp hp₁
      obtain ⟨k1, k2, k3, k4⟩ := (hmemT a₂ b₂ c₂).mp hp₂
      dsimp only at heq
      have ma₁ : a₁ ∈ ({a₂, b₂, c₂} : Finset ℕ) := by rw [← heq]; simp
      have mb₁ : b₁ ∈ ({a₂, b₂, c₂} : Finset ℕ) := by rw [← heq]; simp
      have mc₁ : c₁ ∈ ({a₂, b₂, c₂} : Finset ℕ) := by rw [← heq]; simp
      have ma₂ : a₂ ∈ ({a₁, b₁, c₁} : Finset ℕ) := by rw [heq]; simp
      have mb₂ : b₂ ∈ ({a₁, b₁, c₁} : Finset ℕ) := by rw [heq]; simp
      have mc₂ : c₂ ∈ ({a₁, b₁, c₁} : Finset ℕ) := by rw [heq]; simp
      simp only [mem_insert, mem_singleton] at ma₁ mb₁ mc₁ ma₂ mb₂ mc₂
      simp only [Prod.mk.injEq]
      omega
    · intro S hS
      rw [mem_filter, mem_powersetCard] at hS
      obtain ⟨⟨hsub, hcard⟩, hgap⟩ := hS
      let l := S.sort (· ≤ ·)
      have hlen : l.length = 3 := by rw [length_sort, hcard]
      have hsorted : l.Sorted (· < ·) := S.sort_sorted_lt
      have hmeml : ∀ x, x ∈ l ↔ x ∈ S := fun x => S.mem_sort (· ≤ ·)
      match hl : l with
      | [a, b, c] =>
        rw [List.Sorted, List.pairwise_cons] at hsorted
        have hab : a < b := hsorted.1 b (by simp)
        have hbc : b < c := (List.pairwise_cons.mp hsorted.2).1 c (by simp)
        have haS : a ∈ S := (hmeml a).mp (by simp)
        have hbS : b ∈ S := (hmeml b).mp (by simp)
        have hcS : c ∈ S := (hmeml c).mp (by simp)
        have haI := mem_Icc.mp (hsub haS)
        have hcI := mem_Icc.mp (hsub hcS)
        have hne1 : a + 1 ≠ b := fun h => (hgap a haS).2 (h ▸ hbS)
        have hne2 : b + 1 ≠ c := fun h => (hgap b hbS).2 (h ▸ hcS)
        refine ⟨(a, b, c), (hmemT a b c).mpr ⟨haI.1, by omega, by omega, hcI.2⟩, ?_⟩
        ext x
        rw [← hmeml x]
        simp
      | [] | [_] | [_, _] | _ :: _ :: _ :: _ :: _ =>
        simp at hlen
  rw [hbij]
  have hTcard : T.card = ∑ a ∈ Icc 1 16, ∑ b ∈ Icc (a + 2) 18, (20 + 1 - (b + 2)) := by
    dsimp [T]
    rw [card_biUnion]
    · refine sum_congr rfl fun a _ => ?_
      rw [card_biUnion]
      · refine sum_congr rfl fun b _ => ?_
        rw [card_image_of_injective _ (fun _ _ h => by simpa using h), Nat.card_Icc]
      · intro b₁ _ b₂ _ hne
        change Disjoint _ _
        rw [disjoint_left]
        rintro ⟨x, y, z⟩ h₁ h₂
        simp only [mem_image, Prod.mk.injEq] at h₁ h₂
        obtain ⟨_, _, _, rfl, _⟩ := h₁
        obtain ⟨_, _, _, rfl, _⟩ := h₂
        exact hne rfl
    · intro a₁ _ a₂ _ hne
      change Disjoint _ _
      rw [disjoint_left]
      rintro ⟨x, y, z⟩ h₁ h₂
      simp only [mem_biUnion, mem_image, Prod.mk.injEq] at h₁ h₂
      obtain ⟨_, _, _, _, rfl, _, _⟩ := h₁
      obtain ⟨_, _, _, _, rfl, _, _⟩ := h₂
      exact hne rfl
  rw [hTcard]
  decide
