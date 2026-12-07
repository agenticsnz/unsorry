import Mathlib

open Finset symmDiff

private lemma gray_code_fin : ∀ n : ℕ,
    ∃ s : Fin (2 ^ n) → Set (Fin n),
      s 0 = ∅ ∧
      Function.Bijective s ∧
      (∀ i : Fin (2 ^ n), (hi : i.1 + 1 < 2 ^ n) →
        (s i ∆ s ⟨i.1 + 1, hi⟩).ncard = 1)
  | 0 =>
    ⟨fun _ => ∅, rfl,
     ⟨fun a b _ => Fin.ext (by have := a.isLt; have := b.isLt; omega),
      fun t => ⟨⟨0, Nat.zero_lt_one⟩, by ext x; exact Fin.elim0 x⟩⟩,
     fun i hi => by omega⟩
  | n + 1 => by
    obtain ⟨s, hs0, hbij, hstep⟩ := gray_code_fin n
    have hpow : 2 ^ (n + 1) = 2 ^ n * 2 := pow_succ 2 n
    have hpow_pos : 0 < 2 ^ n := by positivity
    let emb : Set (Fin n) → Set (Fin (n + 1)) := fun A => Fin.castSucc '' A
    let emb1 : Set (Fin n) → Set (Fin (n + 1)) := fun A => insert (Fin.last n) (emb A)
    have hlast_not : ∀ A : Set (Fin n), Fin.last n ∉ emb A := by
      rintro A ⟨x, _, hx⟩
      exact Fin.castSucc_ne_last x hx
    have hemb_inj : Function.Injective emb := Set.image_injective.mpr (Fin.castSucc_injective n)
    have hemb_symm : ∀ A B : Set (Fin n), emb A ∆ emb B = emb (A ∆ B) := fun A B => by
      ext x
      simp only [emb, Set.mem_symmDiff, Set.mem_image]
      constructor
      · rintro (⟨⟨a, ha, rfl⟩, hnb⟩ | ⟨⟨b, hb, rfl⟩, hna⟩)
        · exact ⟨a, Or.inl ⟨ha, fun hb => hnb ⟨a, hb, rfl⟩⟩, rfl⟩
        · exact ⟨b, Or.inr ⟨hb, fun ha => hna ⟨b, ha, rfl⟩⟩, rfl⟩
      · rintro ⟨a, (⟨ha, hnb⟩ | ⟨hb, hna⟩), rfl⟩
        · left; exact ⟨⟨a, ha, rfl⟩, fun ⟨b, hb, hab⟩ => hnb (Fin.castSucc_injective _ hab ▸ hb)⟩
        · right; exact ⟨⟨a, hb, rfl⟩, fun ⟨b, ha, hab⟩ => hna (Fin.castSucc_injective _ hab ▸ ha)⟩
    have hemb1_symm : ∀ A B : Set (Fin n), emb1 A ∆ emb1 B = emb (A ∆ B) := fun A B => by
      rw [← hemb_symm]
      ext x
      simp only [emb1, Set.mem_symmDiff, Set.mem_insert_iff]
      by_cases hx : x = Fin.last n
      · subst hx; simp [hlast_not]
      · simp [hx]
    have hncard_emb : ∀ C : Set (Fin n), (emb C).ncard = C.ncard := fun C =>
      Set.ncard_image_of_injective C (Fin.castSucc_injective n)
    let s' : Fin (2 ^ (n + 1)) → Set (Fin (n + 1)) := fun i =>
      if h : i.1 < 2 ^ n then
        emb (s ⟨i.1, h⟩)
      else
        emb1 (s ⟨2 ^ (n + 1) - 1 - i.1, by have := i.isLt; omega⟩)
    refine ⟨s', ?_, ⟨?_, ?_⟩, ?_⟩
    · simp [s', hpow_pos, hs0, emb]
    · intro i j hij
      dsimp only [s'] at hij
      by_cases hi : i.1 < 2 ^ n <;> by_cases hj : j.1 < 2 ^ n
      · simp only [hi, hj, ↓reduceDIte] at hij
        have heq := hbij.1 (hemb_inj hij)
        exact Fin.ext (by simpa using congr_arg Fin.val heq)
      · simp only [hi, hj, ↓reduceDIte] at hij
        exfalso
        have hmem : Fin.last n ∈ emb (s ⟨i.1, hi⟩) := hij ▸ Set.mem_insert _ _
        exact hlast_not _ hmem
      · simp only [hi, hj, ↓reduceDIte] at hij
        exfalso
        have hmem : Fin.last n ∈ emb (s ⟨j.1, hj⟩) := hij.symm ▸ Set.mem_insert _ _
        exact hlast_not _ hmem
      · simp only [hi, hj, ↓reduceDIte] at hij
        have hemb_eq : emb (s ⟨2 ^ (n + 1) - 1 - i.1, by have := i.isLt; omega⟩) =
            emb (s ⟨2 ^ (n + 1) - 1 - j.1, by have := j.isLt; omega⟩) := by
          ext x
          have hx := congr_arg (fun S => x ∈ S) hij
          by_cases hxl : x = Fin.last n
          · subst hxl; simp [hlast_not]
          · simpa [emb1, hxl] using hx
        have hidx := congr_arg Fin.val (hbij.1 (hemb_inj hemb_eq))
        dsimp only at hidx
        apply Fin.ext
        have := i.isLt; have := j.isLt
        omega
    · intro t
      let A : Set (Fin n) := Fin.castSucc ⁻¹' t
      obtain ⟨k, hk⟩ := hbij.2 A
      have hdecomp : ∀ x : Fin (n + 1), x ≠ Fin.last n → (x ∈ t ↔ x ∈ emb A) := by
        intro x hx
        obtain ⟨y, rfl⟩ := Fin.eq_castSucc_of_ne_last hx
        simp [emb, A, (Fin.castSucc_injective n).eq_iff]
      by_cases hlast : Fin.last n ∈ t
      · refine ⟨⟨2 ^ (n + 1) - 1 - k.1, by have := k.isLt; omega⟩, ?_⟩
        have hnot : ¬ (2 ^ (n + 1) - 1 - k.1 < 2 ^ n) := by have := k.isLt; omega
        simp only [s', hnot, ↓reduceDIte]
        have hkeq : (⟨2 ^ (n + 1) - 1 - (2 ^ (n + 1) - 1 - k.1), by have := k.isLt; omega⟩ :
            Fin (2 ^ n)) = k := Fin.ext (by dsimp only; have := k.isLt; omega)
        rw [hkeq, hk]
        ext x
        by_cases hx : x = Fin.last n
        · subst hx; simp [emb1, hlast]
        · simp [emb1, hx, hdecomp x hx]
      · refine ⟨⟨k.1, by have := k.isLt; omega⟩, ?_⟩
        simp only [s', k.isLt, ↓reduceDIte, Fin.eta, hk]
        ext x
        by_cases hx : x = Fin.last n
        · subst hx; simp [hlast_not, hlast]
        · exact (hdecomp x hx).symm
    · intro i hi
      by_cases h1 : i.1 + 1 < 2 ^ n
      · have h0 : i.1 < 2 ^ n := by omega
        simp only [s', h0, h1, ↓reduceDIte, hemb_symm, hncard_emb]
        exact hstep ⟨i.1, h0⟩ h1
      · by_cases h0 : i.1 < 2 ^ n
        · have hnot : ¬ (i.1 + 1 < 2 ^ n) := h1
          simp only [s', h0, hnot, ↓reduceDIte]
          have hidx : (⟨2 ^ (n + 1) - 1 - (i.1 + 1), by omega⟩ :
              Fin (2 ^ n)) = ⟨i.1, h0⟩ := Fin.ext (by dsimp only; omega)
          rw [hidx]
          have hsing : emb (s ⟨i.1, h0⟩) ∆ emb1 (s ⟨i.1, h0⟩) = {Fin.last n} := by
            ext x
            simp only [emb1, Set.mem_symmDiff, Set.mem_insert_iff, Set.mem_singleton_iff]
            by_cases hx : x = Fin.last n
            · subst hx; simp [hlast_not]
            · simp [hx]
          rw [hsing, Set.ncard_singleton]
        · have hnot1 : ¬ (i.1 + 1 < 2 ^ n) := by omega
          simp only [s', h0, hnot1, ↓reduceDIte, hemb1_symm, hncard_emb]
          rw [symmDiff_comm]
          let j : Fin (2 ^ n) := ⟨2 ^ (n + 1) - 1 - (i.1 + 1), by omega⟩
          have hj : j.1 + 1 < 2 ^ n := by simp only [j]; omega
          have hidx : (⟨2 ^ (n + 1) - 1 - i.1, by omega⟩ : Fin (2 ^ n)) =
              ⟨j.1 + 1, hj⟩ := Fin.ext (by simp only [j]; omega)
          rw [hidx]
          exact hstep j hj

theorem putnam_1968_a3 (α : Type*) [Finite α] :
    ∃ (n : ℕ) (s : Fin (2 ^ n) → Set α),
      s 0 = ∅ ∧
      (∀ t, ∃! i, s i = t) ∧
      (∀ i, i.1 + 1 < 2 ^ n → (s i ∆ s (i + 1)).ncard = 1) := by
  obtain ⟨n, ⟨e⟩⟩ := Finite.exists_equiv_fin α
  obtain ⟨s, hs0, hbij, hstep⟩ := gray_code_fin n
  let sα : Fin (2 ^ n) → Set α := fun i => e.symm '' s i
  refine ⟨n, sα, ?_, ?_, ?_⟩
  · simp [sα, hs0]
  · intro t
    obtain ⟨i, hi⟩ := hbij.2 (e '' t)
    refine ⟨i, ?_, fun j hj => ?_⟩
    · simp only [sα, hi, Set.image_image, Equiv.symm_apply_apply, Set.image_id']
    · apply hbij.1
      rw [hi]
      ext x
      have := congr_arg (fun S => e.symm x ∈ S) hj
      simpa [sα, e.symm.injective.eq_iff] using this
  · intro i hi
    have hsucc : i + 1 = ⟨i.1 + 1, hi⟩ := by
      apply Fin.ext
      change (i.1 + 1 % (2 ^ n)) % (2 ^ n) = i.1 + 1
      have h2 : 1 < 2 ^ n := by omega
      rw [Nat.mod_eq_of_lt h2, Nat.mod_eq_of_lt hi]
    rw [hsucc]
    have hsymm : sα i ∆ sα ⟨i.1 + 1, hi⟩ = e.symm '' (s i ∆ s ⟨i.1 + 1, hi⟩) := by
      ext x
      simp only [sα, Set.mem_symmDiff, Set.mem_image]
      constructor
      · rintro (⟨⟨a, ha, rfl⟩, hnb⟩ | ⟨⟨b, hb, rfl⟩, hna⟩)
        · exact ⟨a, Or.inl ⟨ha, fun hb => hnb ⟨a, hb, rfl⟩⟩, rfl⟩
        · exact ⟨b, Or.inr ⟨hb, fun ha => hna ⟨b, ha, rfl⟩⟩, rfl⟩
      · rintro ⟨a, (⟨ha, hnb⟩ | ⟨hb, hna⟩), rfl⟩
        · left; exact ⟨⟨a, ha, rfl⟩, fun ⟨b, hb, hab⟩ => hnb (e.symm.injective hab ▸ hb)⟩
        · right; exact ⟨⟨a, hb, rfl⟩, fun ⟨b, ha, hab⟩ => hna (e.symm.injective hab ▸ ha)⟩
    rw [hsymm, Set.ncard_image_of_injective _ e.symm.injective]
    exact hstep i hi
