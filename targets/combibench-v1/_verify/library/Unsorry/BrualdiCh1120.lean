import Mathlib

/-!
Goal `brualdi-ch11-20` (Brualdi, Chapter 11, Exercise 20):
Every finite simple graph `G` on `n ≥ 1` vertices with at least
`(n - 1) * (n - 2) / 2 + 1` edges is connected. If `G` were disconnected,
splitting `V` into the connected component `A` of a vertex `v₀` (`|A| = a ≥ 1`)
and its complement `B` (`|B| = b ≥ 1`, `a + b = n`) bounds degrees by `a - 1`
on `A` and `b - 1` on `B`, so the handshaking lemma gives
`2 * |E(G)| ≤ a * (a - 1) + b * (b - 1) ≤ (n - 1) * (n - 2)`, contradicting `h`.
-/

theorem brualdi_ch11_20 {V : Type*} [Fintype V] (n : ℕ) (hn : n ≥ 1) (hV : Fintype.card V = n)
    (G : SimpleGraph V) (h : (n - 1) * (n - 2) / 2 + 1 ≤ (SimpleGraph.edgeSet G).ncard) :
    G.Connected := by
  classical
  haveI : Nonempty V := Fintype.card_pos_iff.mp (by omega)
  by_contra hnc
  obtain ⟨v₀⟩ := ‹Nonempty V›
  let A : Finset V := Finset.univ.filter (fun v => G.Reachable v₀ v)
  let B : Finset V := Finset.univ.filter (fun v => ¬ G.Reachable v₀ v)
  have hv₀ : v₀ ∈ A := by simp [A]
  have ha : 1 ≤ A.card := Finset.one_le_card.mpr ⟨v₀, hv₀⟩
  have hb : 1 ≤ B.card := by
    by_contra hnb
    have hBempty : B = ∅ := Finset.card_eq_zero.mp (by omega)
    apply hnc
    refine SimpleGraph.Connected.mk fun u w => ?_
    have hu : G.Reachable v₀ u := by
      by_contra hnu
      have : u ∈ B := by simp [B, hnu]
      rw [hBempty] at this
      exact Finset.notMem_empty u this
    have hw : G.Reachable v₀ w := by
      by_contra hnw
      have : w ∈ B := by simp [B, hnw]
      rw [hBempty] at this
      exact Finset.notMem_empty w this
    exact hu.symm.trans hw
  have hdisj : Disjoint A B := by
    rw [Finset.disjoint_left]
    intro v hvA hvB
    simp only [A, B, Finset.mem_filter, Finset.mem_univ, true_and] at hvA hvB
    exact hvB hvA
  have hunion : A ∪ B = Finset.univ := by
    ext v; simp [A, B, em]
  have hab : A.card + B.card = n := by
    rw [← Finset.card_union_of_disjoint hdisj, hunion, Finset.card_univ, hV]
  have hdegA : ∀ v ∈ A, G.degree v ≤ A.card - 1 := by
    intro v hv
    have hsub : G.neighborFinset v ⊆ A.erase v := by
      intro w hw
      rw [SimpleGraph.mem_neighborFinset] at hw
      rw [Finset.mem_erase]
      refine ⟨hw.ne.symm, ?_⟩
      simp only [A, Finset.mem_filter, Finset.mem_univ, true_and] at hv ⊢
      exact hv.trans hw.reachable
    simpa [SimpleGraph.card_neighborFinset_eq_degree, Finset.card_erase_of_mem hv] using
      Finset.card_le_card hsub
  have hdegB : ∀ v ∈ B, G.degree v ≤ B.card - 1 := by
    intro v hv
    have hsub : G.neighborFinset v ⊆ B.erase v := by
      intro w hw
      rw [SimpleGraph.mem_neighborFinset] at hw
      rw [Finset.mem_erase]
      refine ⟨hw.ne.symm, ?_⟩
      simp only [B, Finset.mem_filter, Finset.mem_univ, true_and] at hv ⊢
      intro hreach
      exact hv (hreach.trans hw.symm.reachable)
    simpa [SimpleGraph.card_neighborFinset_eq_degree, Finset.card_erase_of_mem hv] using
      Finset.card_le_card hsub
  have hsum : ∑ v : V, G.degree v ≤ A.card * (A.card - 1) + B.card * (B.card - 1) := by
    rw [← hunion, Finset.sum_union hdisj]
    have sA : ∑ v ∈ A, G.degree v ≤ ∑ _v ∈ A, (A.card - 1) := Finset.sum_le_sum hdegA
    have sB : ∑ v ∈ B, G.degree v ≤ ∑ _v ∈ B, (B.card - 1) := Finset.sum_le_sum hdegB
    simp only [Finset.sum_const, smul_eq_mul] at sA sB
    exact Nat.add_le_add sA sB
  have hhand : 2 * G.edgeFinset.card = ∑ v : V, G.degree v :=
    G.sum_degrees_eq_twice_card_edges.symm
  have hncard : (SimpleGraph.edgeSet G).ncard = G.edgeFinset.card := by
    rw [← SimpleGraph.coe_edgeFinset, Set.ncard_coe_finset]
  have hquad : A.card * (A.card - 1) + B.card * (B.card - 1) ≤ (n - 1) * (n - 2) := by
    have ha_z : (1 : ℤ) ≤ A.card := by exact_mod_cast ha
    have hb_z : (1 : ℤ) ≤ B.card := by exact_mod_cast hb
    have hab_z : (A.card : ℤ) + B.card = n := by exact_mod_cast hab
    have hnn : (0 : ℤ) ≤ 2 * ((A.card : ℤ) - 1) * ((B.card : ℤ) - 1) := by nlinarith
    zify [ha, hb, show 1 ≤ n by omega, show 2 ≤ n by omega]
    nlinarith [hnn, hab_z]
  omega
