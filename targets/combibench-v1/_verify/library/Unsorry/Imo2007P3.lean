import Mathlib

private lemma cliqueNum_eq_zero_of_isEmpty {α : Type*} [IsEmpty α] (G : SimpleGraph α) :
    G.cliqueNum = 0 := by
  unfold SimpleGraph.cliqueNum
  have hset : {n : ℕ | ∃ s : Finset α, G.IsNClique n s} = {0} := by
    ext n
    simp only [Set.mem_setOf_eq, Set.mem_singleton_iff]
    constructor
    · rintro ⟨s, hs⟩
      have hs0 : s = ∅ := Finset.eq_empty_of_isEmpty s
      rw [← hs.2, hs0, Finset.card_empty]
    · rintro rfl
      exact ⟨∅, by simp⟩
  rw [hset, csSup_singleton]

private lemma cliqueNum_eq_one_of_subsingleton {α : Type*} [Nonempty α] [Subsingleton α]
    (G : SimpleGraph α) : G.cliqueNum = 1 := by
  unfold SimpleGraph.cliqueNum
  have hne : ({n : ℕ | ∃ s : Finset α, G.IsNClique n s}).Nonempty :=
    ⟨0, ∅, by simp⟩
  have hbdd : BddAbove {n : ℕ | ∃ s : Finset α, G.IsNClique n s} := by
    refine ⟨1, ?_⟩
    rintro n ⟨s, hs⟩
    rw [← hs.2]
    exact Finset.card_le_one.mpr (fun x _ y _ => Subsingleton.elim x y)
  apply le_antisymm
  · refine csSup_le hne ?_
    rintro n ⟨s, hs⟩
    rw [← hs.2]
    exact Finset.card_le_one.mpr (fun x _ y _ => Subsingleton.elim x y)
  · rcases ‹Nonempty α› with ⟨v⟩
    refine le_csSup hbdd ⟨{v}, ?_⟩
    exact ⟨by rw [Finset.coe_singleton]; exact Set.pairwise_singleton _ _, Finset.card_singleton v⟩

private lemma cliqueNum_eq_one_of_edgeless {α : Type*} [Nonempty α]
    (G : SimpleGraph α) (hG : ∀ x y : α, ¬ G.Adj x y) : G.cliqueNum = 1 := by
  unfold SimpleGraph.cliqueNum
  have hne : ({n : ℕ | ∃ s : Finset α, G.IsNClique n s}).Nonempty :=
    ⟨0, ∅, by simp⟩
  have hle1 : ∀ n ∈ {n : ℕ | ∃ s : Finset α, G.IsNClique n s}, n ≤ 1 := by
    rintro n ⟨s, hs⟩
    rw [← hs.2]
    refine Finset.card_le_one.mpr ?_
    intro x hx y hy
    by_contra hxy
    exact hG x y (hs.1 hx hy hxy)
  have hbdd : BddAbove {n : ℕ | ∃ s : Finset α, G.IsNClique n s} := ⟨1, hle1⟩
  apply le_antisymm
  · exact csSup_le hne hle1
  · rcases ‹Nonempty α› with ⟨v⟩
    refine le_csSup hbdd ⟨{v}, ?_⟩
    exact ⟨by rw [Finset.coe_singleton]; exact Set.pairwise_singleton _ _, Finset.card_singleton v⟩

theorem imo_2007_p3 {player : Type} [Fintype player] (math_competiton : SimpleGraph player)
    (h : Even math_competiton.cliqueNum) :
    ∃ a : SimpleGraph.Subgraph math_competiton, a.coe.cliqueNum = aᶜ.coe.cliqueNum := by
  by_cases hE : IsEmpty player
  · refine ⟨⊥, ?_⟩
    haveI : IsEmpty (⊥ : SimpleGraph.Subgraph math_competiton).verts := ⟨fun x => hE.false x.1⟩
    haveI : IsEmpty ((⊥ : SimpleGraph.Subgraph math_competiton)ᶜ).verts :=
      ⟨fun x => hE.false x.1⟩
    rw [cliqueNum_eq_zero_of_isEmpty, cliqueNum_eq_zero_of_isEmpty]
  · rw [not_isEmpty_iff] at hE
    have hnotSub : ¬ Subsingleton player := by
      intro hSub
      have h1 : math_competiton.cliqueNum = 1 := cliqueNum_eq_one_of_subsingleton math_competiton
      rw [h1] at h
      rcases h with ⟨k, hk⟩
      omega
    have ⟨v, w, hvw⟩ : ∃ v w : player, v ≠ w := by
      by_contra hcon
      push_neg at hcon
      exact hnotSub ⟨hcon⟩
    let a : SimpleGraph.Subgraph math_competiton := {
      verts := {v}ᶜ
      Adj := fun _ _ => False
      adj_sub := fun h => h.elim
      edge_vert := fun h => h.elim
      symm := fun _ _ h => h.elim
    }
    let b : SimpleGraph.Subgraph math_competiton := {
      verts := {v}
      Adj := fun _ _ => False
      adj_sub := fun h => h.elim
      edge_vert := fun h => h.elim
      symm := fun _ _ h => h.elim
    }
    have ha_ne : Nonempty a.verts := ⟨⟨w, fun hw => hvw hw.symm⟩⟩
    have ha_cn : a.coe.cliqueNum = 1 :=
      cliqueNum_eq_one_of_edgeless a.coe (fun _ _ h => h)
    have hba_le : b ⊓ a ≤ ⊥ := by
      constructor
      · intro x hx
        exact hx.2 hx.1
      · simp [a, b]
    have hb_le : b ≤ aᶜ := le_compl_iff_disjoint_right.mpr (disjoint_iff_inf_le.mpr hba_le)
    have hv_mem : v ∈ aᶜ.verts := hb_le.1 (Set.mem_singleton v)
    have hac_ne : Nonempty aᶜ.verts := ⟨⟨v, hv_mem⟩⟩
    have hac_sub : Subsingleton aᶜ.verts := by
      refine ⟨fun x y => Subtype.ext ?_⟩
      have hinf : a ⊓ aᶜ = ⊥ := disjoint_iff.mp disjoint_compl_right
      have hdisj : a.verts ∩ aᶜ.verts = ∅ := congrArg SimpleGraph.Subgraph.verts hinf
      have hx_eq : x.1 = v := by
        by_contra hxv
        have hmem : x.1 ∈ a.verts ∩ aᶜ.verts := ⟨hxv, x.2⟩
        rw [hdisj] at hmem
        exact hmem
      have hy_eq : y.1 = v := by
        by_contra hyv
        have hmem : y.1 ∈ a.verts ∩ aᶜ.verts := ⟨hyv, y.2⟩
        rw [hdisj] at hmem
        exact hmem
      exact hx_eq.trans hy_eq.symm
    have hac_cn : aᶜ.coe.cliqueNum = 1 := cliqueNum_eq_one_of_subsingleton aᶜ.coe
    exact ⟨a, ha_cn.trans hac_cn.symm⟩
