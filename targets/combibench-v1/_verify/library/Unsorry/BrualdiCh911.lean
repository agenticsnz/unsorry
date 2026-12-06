import Mathlib

variable {α : Type*}
structure SDR {n : ℕ} (A : Fin n → Finset α) where
  toFun : Fin n → α
  mem_Ai : ∀ i, toFun i ∈ A i
  pairwise : ∀ i j, i ≠ j → toFun i ≠ toFun j
instance {n : ℕ} (A : Fin n → Finset α) : CoeFun (SDR A) (fun _ => Fin n → α) where
  coe s := s.toFun
noncomputable instance {n : ℕ} (A : Fin n → Finset α) : Fintype (SDR A) := by
  classical
  let Y := Finset.biUnion (@Finset.univ (Fin n) _) A
  if h : Nonempty (SDR A) then
    exact Fintype.ofSurjective (α := (Fin n → Y))
      (fun f ↦ if h1 : (∃(g : SDR A), ∀ i, f i = g i) then ⟨fun i => f i,
          fun i ↦ by have ⟨g, hg⟩ := h1; simp [hg, g.mem_Ai],
          fun i j hij ↦ by have ⟨g, hg⟩ := h1; simp [hg, g.pairwise i j hij]⟩
        else Classical.choice (α := (SDR A)) h) <| fun g ↦
          ⟨fun i => ⟨g i, by simp [Y]; use i; simp [g.mem_Ai]⟩, by
            simp; suffices ∃ (g' : SDR A), ∀ (i : Fin n), g.toFun i = g'.toFun i by simp [this]
            use g; simp⟩
  else exact fintypeOfNotInfinite (fun h1 ↦ by aesop)

private noncomputable def sdrEquivDerangements (n : ℕ) (A : Fin n → Finset ℕ)
    (hA : ∀ i, A i = Finset.Icc 1 n \ {i.1 + 1}) :
    SDR A ≃ derangements (Fin n) where
  toFun s := by
    have hmem : ∀ i : Fin n, 1 ≤ s.toFun i ∧ s.toFun i ≤ n ∧ s.toFun i ≠ i.1 + 1 := by
      intro i
      have hi := s.mem_Ai i
      rw [hA i, Finset.mem_sdiff, Finset.mem_Icc, Finset.mem_singleton] at hi
      exact ⟨hi.1.1, hi.1.2, hi.2⟩
    let f : Fin n → Fin n := fun i => ⟨s.toFun i - 1, by have := hmem i; omega⟩
    have hinj : Function.Injective f := by
      intro i j hij
      by_contra hne
      have hv : s.toFun i - 1 = s.toFun j - 1 := congr_arg Fin.val hij
      have hi := (hmem i).1
      have hj := (hmem j).1
      exact s.pairwise i j hne (by omega)
    have hbij : Function.Bijective f := Finite.injective_iff_bijective.mp hinj
    refine ⟨Equiv.ofBijective f hbij, fun i hi => ?_⟩
    have hv : s.toFun i - 1 = i.1 := congr_arg Fin.val hi
    have h := hmem i
    omega
  invFun σ :=
    { toFun := fun i => (σ.1 i).1 + 1
      mem_Ai := fun i => by
        rw [hA i, Finset.mem_sdiff, Finset.mem_Icc, Finset.mem_singleton]
        refine ⟨⟨by omega, by omega⟩, fun h => ?_⟩
        exact σ.2 i (Fin.ext (by omega))
      pairwise := fun i j hij h => hij (σ.1.injective (Fin.ext (by omega))) }
  left_inv s := by
    cases s with
    | mk toFun mem_Ai pairwise =>
      simp only [SDR.mk.injEq]
      funext i
      have hi := mem_Ai i
      rw [hA i, Finset.mem_sdiff, Finset.mem_Icc] at hi
      dsimp only [Equiv.ofBijective_apply]
      omega
  right_inv σ := by
    apply Subtype.ext
    ext i
    simp

theorem brualdi_ch9_11 (n : ℕ) (hn : n > 1) (A : Fin n → Finset ℕ)
    (hA : ∀ i, A i = Finset.Icc 1 n \ {i.1 + 1}) :
    Nonempty (SDR A) ∧ Fintype.card (SDR A) = numDerangements n := by
  have hne : Nonempty (SDR A) := by
    refine ⟨{
      toFun := fun i => (i.1 + 1) % n + 1
      mem_Ai := fun i => by
        rw [hA i, Finset.mem_sdiff, Finset.mem_Icc, Finset.mem_singleton]
        have hlt : (i.1 + 1) % n < n := Nat.mod_lt _ (by omega)
        refine ⟨⟨by omega, by omega⟩, fun h => ?_⟩
        by_cases hc : i.1 + 1 < n
        · rw [Nat.mod_eq_of_lt hc] at h; omega
        · have heq : i.1 + 1 = n := by omega
          rw [heq, Nat.mod_self] at h; omega
      pairwise := fun i j hij h => by
        have hmod : (i.1 + 1) % n = (j.1 + 1) % n := by omega
        by_cases hi : i.1 + 1 < n <;> by_cases hj : j.1 + 1 < n
        · rw [Nat.mod_eq_of_lt hi, Nat.mod_eq_of_lt hj] at hmod
          exact hij (Fin.ext (by omega))
        · have heq : j.1 + 1 = n := by omega
          rw [Nat.mod_eq_of_lt hi, heq, Nat.mod_self] at hmod
          omega
        · have heq : i.1 + 1 = n := by omega
          rw [heq, Nat.mod_self, Nat.mod_eq_of_lt hj] at hmod
          omega
        · exact hij (Fin.ext (by omega))
    }⟩
  refine ⟨hne, ?_⟩
  rw [Fintype.card_congr (sdrEquivDerangements n A hA),
    card_derangements_eq_numDerangements, Fintype.card_fin]
