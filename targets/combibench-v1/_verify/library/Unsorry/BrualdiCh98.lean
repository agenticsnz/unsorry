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
abbrev A : Fin 6 → Finset ℕ := fun i ↦ match i with
  | 1 => {1, 2}
  | 2 => {2, 3}
  | 3 => {3, 4}
  | 4 => {4, 5}
  | 5 => {5, 6}
  | 6 => {6, 1}

-- The two orientations of the cycle give distinct representative systems.
private def leftSDR : SDR A :=
  ⟨![6, 1, 2, 3, 4, 5], by decide, by decide⟩

private def rightSDR : SDR A :=
  ⟨![1, 2, 3, 4, 5, 6], by decide, by decide⟩

private theorem eq_of_same_choices {u v : SDR A} (h : ∀ i, u i = v i) : u = v := by
  cases u
  cases v
  congr 1
  exact funext h

theorem brualdi_ch9_8 : Fintype.card (SDR A) = 2 := by
  -- Adjacent choices cannot coincide, so the choice at zero forces all the others.
  have exhaustive (s : SDR A) : s = leftSDR ∨ s = rightSDR := by
    have h0 : s 0 = 6 ∨ s 0 = 1 := by simpa [A] using s.mem_Ai 0
    have h1 : s 1 = 1 ∨ s 1 = 2 := by simpa [A] using s.mem_Ai 1
    have h2 : s 2 = 2 ∨ s 2 = 3 := by simpa [A] using s.mem_Ai 2
    have h3 : s 3 = 3 ∨ s 3 = 4 := by simpa [A] using s.mem_Ai 3
    have h4 : s 4 = 4 ∨ s 4 = 5 := by simpa [A] using s.mem_Ai 4
    have h5 : s 5 = 5 ∨ s 5 = 6 := by simpa [A] using s.mem_Ai 5
    have d01 : s 0 ≠ s 1 := s.pairwise 0 1 (by decide)
    have d12 : s 1 ≠ s 2 := s.pairwise 1 2 (by decide)
    have d23 : s 2 ≠ s 3 := s.pairwise 2 3 (by decide)
    have d34 : s 3 ≠ s 4 := s.pairwise 3 4 (by decide)
    have d45 : s 4 ≠ s 5 := s.pairwise 4 5 (by decide)
    have d50 : s 5 ≠ s 0 := s.pairwise 5 0 (by decide)
    rcases h0 with h | h
    · left
      apply eq_of_same_choices
      intro i
      fin_cases i <;> simp [leftSDR] <;> omega
    · right
      apply eq_of_same_choices
      intro i
      fin_cases i <;> simp [rightSDR] <;> omega
  let choose : Bool → SDR A := fun b => if b then leftSDR else rightSDR
  have hbij : Function.Bijective choose := by
    constructor
    · intro b c he
      have h := congrArg (fun s : SDR A => s 0) he
      cases b <;> cases c <;> simp [choose, leftSDR, rightSDR] at h ⊢
    · intro s
      rcases exhaustive s with rfl | rfl
      · exact ⟨true, rfl⟩
      · exact ⟨false, rfl⟩
  exact (Fintype.card_congr (Equiv.ofBijective choose hbij)).symm.trans Fintype.card_bool
