import Mathlib

def weight_of_left_pan {n : ℕ} (σ : Equiv.Perm (Fin n)) (place_left : Fin n → Bool) (step : ℕ) : ℕ :=
  ∑ j with place_left j = true ∧ σ j ≤ step, 2 ^ j.1
def weight_of_right_pan {n : ℕ} (σ : Equiv.Perm (Fin n)) (place_left : Fin n → Bool) (step : ℕ) : ℕ :=
  ∑ j with place_left j = false ∧ σ j ≤ step, 2 ^ j.1
def is_valid_placement {n : ℕ} (σ : Equiv.Perm (Fin n)) (place_left : Fin n → Bool) : Prop :=
  ∀ step : Fin n, weight_of_right_pan σ place_left step ≤ weight_of_left_pan σ place_left step
instance {n : ℕ} (σ : Equiv.Perm (Fin n)) (place_left : Fin n → Bool) :
  Decidable (is_valid_placement σ place_left) := by
  simp [is_valid_placement]; infer_instance
abbrev all_placements (n : ℕ) :=
  Finset.product (@Finset.univ (Equiv.Perm (Fin n)) _) (@Finset.univ (Fin n → Bool) _)
abbrev valid_placements (n : ℕ) :=
  all_placements n |>.filter (fun (σ, f) => is_valid_placement σ f)

private lemma sum_two_pow_range (m : ℕ) : ∑ i ∈ Finset.range m, 2 ^ i = 2 ^ m - 1 := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [Finset.sum_range_succ, ih, pow_succ]
    have h1 : 1 ≤ 2 ^ m := Nat.one_le_pow m 2 (by norm_num)
    omega

private lemma sum_two_pow_lt_of_lt {n : ℕ} (S : Finset (Fin n)) (m : Fin n)
    (hlt : ∀ j ∈ S, j < m) : ∑ j ∈ S, 2 ^ j.1 < 2 ^ m.1 := by
  have hsub : S.image Fin.val ⊆ Finset.range m.1 := by
    intro x hx
    rcases Finset.mem_image.mp hx with ⟨j, hj, rfl⟩
    exact Finset.mem_range.mpr (hlt j hj)
  have heq : ∑ j ∈ S, 2 ^ j.1 = ∑ x ∈ S.image Fin.val, 2 ^ x := by
    rw [Finset.sum_image]
    intro a _ b _ hab
    exact Fin.ext hab
  have hle : ∑ x ∈ S.image Fin.val, 2 ^ x ≤ ∑ x ∈ Finset.range m.1, 2 ^ x :=
    Finset.sum_le_sum_of_subset hsub
  rw [heq]
  have h1 : 1 ≤ 2 ^ m.1 := Nat.one_le_pow m.1 2 (by norm_num)
  rw [sum_two_pow_range] at hle
  omega

private lemma sum_two_pow_ne_of_disjoint {n : ℕ} {A B : Finset (Fin n)}
    (hdisj : Disjoint A B) (hne : (A ∪ B).Nonempty) :
    ∑ i ∈ A, 2 ^ i.1 ≠ ∑ i ∈ B, 2 ^ i.1 := by
  let m : Fin n := (A ∪ B).max' hne
  have hm_mem : m ∈ A ∪ B := Finset.max'_mem (A ∪ B) hne
  rcases Finset.mem_union.mp hm_mem with hmA | hmB
  · have hm_notB : m ∉ B := Finset.disjoint_left.mp hdisj hmA
    have hB_lt : ∑ j ∈ B, 2 ^ j.1 < 2 ^ m.1 := by
      refine sum_two_pow_lt_of_lt B m fun j hj => ?_
      have hle : j ≤ m := Finset.le_max' (A ∪ B) j (Finset.mem_union_right A hj)
      have hne' : j ≠ m := fun h => hm_notB (h ▸ hj)
      exact lt_of_le_of_ne hle hne'
    have hA_ge : 2 ^ m.1 ≤ ∑ i ∈ A, 2 ^ i.1 :=
      Finset.single_le_sum (f := fun i : Fin n => 2 ^ i.1) (fun _ _ => Nat.zero_le _) hmA
    omega
  · have hm_notA : m ∉ A := Finset.disjoint_right.mp hdisj hmB
    have hA_lt : ∑ i ∈ A, 2 ^ i.1 < 2 ^ m.1 := by
      refine sum_two_pow_lt_of_lt A m fun i hi => ?_
      have hle : i ≤ m := Finset.le_max' (A ∪ B) i (Finset.mem_union_left B hi)
      have hne' : i ≠ m := fun h => hm_notA (h ▸ hi)
      exact lt_of_le_of_ne hle hne'
    have hB_ge : 2 ^ m.1 ≤ ∑ j ∈ B, 2 ^ j.1 :=
      Finset.single_le_sum (f := fun j : Fin n => 2 ^ j.1) (fun _ _ => Nat.zero_le _) hmB
    omega

private lemma weights_ne_at_step {n : ℕ} (σ : Equiv.Perm (Fin n)) (f : Fin n → Bool)
    (step : Fin n) :
    weight_of_right_pan σ f step ≠ weight_of_left_pan σ f step := by
  let A : Finset (Fin n) := Finset.univ.filter fun j => f j = true ∧ (σ j : ℕ) ≤ step.1
  let B : Finset (Fin n) := Finset.univ.filter fun j => f j = false ∧ (σ j : ℕ) ≤ step.1
  have hdisj : Disjoint A B := by
    rw [Finset.disjoint_left]
    intro j hA hB
    have h1 := (Finset.mem_filter.mp hA).2.1
    have h2 := (Finset.mem_filter.mp hB).2.1
    rw [h1] at h2
    exact Bool.noConfusion h2
  have hne : (A ∪ B).Nonempty := by
    let j₀ : Fin n := σ.symm ⟨0, Nat.lt_of_le_of_lt (Nat.zero_le _) step.isLt⟩
    have hj₀ : (σ j₀ : ℕ) ≤ step.1 := by
      simp only [j₀, Equiv.apply_symm_apply]
      exact Nat.zero_le _
    refine ⟨j₀, Finset.mem_union.mpr ?_⟩
    cases hfj : f j₀
    · exact Or.inr (Finset.mem_filter.mpr ⟨Finset.mem_univ _, hfj, hj₀⟩)
    · exact Or.inl (Finset.mem_filter.mpr ⟨Finset.mem_univ _, hfj, hj₀⟩)
  exact (sum_two_pow_ne_of_disjoint hdisj hne).symm

private lemma succAbove_val_le_iff_of_lt {n : ℕ} (k : Fin (n + 1)) (x : Fin n) (s : ℕ)
    (hs : s < k.val) : (k.succAbove x).val ≤ s ↔ x.val ≤ s := by
  simp only [Fin.succAbove]
  split_ifs with h
  · rfl
  · have hk : k.val ≤ x.val := by
      have : ¬ x.val < k.val := h
      omega
    simp only [Fin.val_succ]
    omega

private lemma succAbove_val_le_iff_of_le {n : ℕ} (k : Fin (n + 1)) (x : Fin n) (s : ℕ)
    (hks : k.val ≤ s) (hs1 : 1 ≤ s) : (k.succAbove x).val ≤ s ↔ x.val ≤ s - 1 := by
  simp only [Fin.succAbove]
  split_ifs with h
  · have hx : x.val < k.val := h
    change x.val ≤ s ↔ x.val ≤ s - 1
    omega
  · have hk : k.val ≤ x.val := by
      have : ¬ x.val < k.val := h
      omega
    simp only [Fin.val_succ]
    omega

private lemma exists_succAbove_eq_of_ne {n : ℕ} (k x : Fin (n + 1)) (hne : x ≠ k) :
    ∃ y : Fin n, k.succAbove y = x := by
  have hval : x.val ≠ k.val := fun h => hne (Fin.ext h)
  by_cases hlt : x.val < k.val
  · refine ⟨⟨x.val, by omega⟩, ?_⟩
    apply Fin.ext
    simp only [Fin.succAbove]
    split_ifs with h
    · rfl
    · exfalso; exact h hlt
  · refine ⟨⟨x.val - 1, by omega⟩, ?_⟩
    apply Fin.ext
    simp only [Fin.succAbove]
    split_ifs with h
    · exfalso
      have : x.val - 1 < k.val := h
      omega
    · simp only [Fin.val_succ]; omega

private noncomputable def permLift {n : ℕ} (k : Fin (n + 1)) (σ' : Equiv.Perm (Fin n)) :
    Equiv.Perm (Fin (n + 1)) :=
  Equiv.ofBijective (Fin.cases k fun j => k.succAbove (σ' j))
    ((Fintype.bijective_iff_injective_and_card _).mpr ⟨by
      intro i j
      refine Fin.cases ?_ ?_ i <;> refine Fin.cases ?_ ?_ j
      · intro _; rfl
      · intro j' h
        simp only [Fin.cases_zero, Fin.cases_succ] at h
        exact absurd h.symm (Fin.succAbove_ne k (σ' j'))
      · intro i' h
        simp only [Fin.cases_zero, Fin.cases_succ] at h
        exact absurd h (Fin.succAbove_ne k (σ' i'))
      · intro i' j' h
        simp only [Fin.cases_succ] at h
        exact congr_arg Fin.succ (σ'.injective (Fin.succAbove_right_injective h)), rfl⟩)

private lemma permLift_zero {n : ℕ} (k : Fin (n + 1)) (σ' : Equiv.Perm (Fin n)) :
    permLift k σ' 0 = k := rfl

private lemma permLift_succ {n : ℕ} (k : Fin (n + 1)) (σ' : Equiv.Perm (Fin n)) (j : Fin n) :
    permLift k σ' j.succ = k.succAbove (σ' j) := rfl

private lemma weight_left_lift {n : ℕ} (k : Fin (n + 1)) (σ' : Equiv.Perm (Fin n))
    (b : Bool) (f' : Fin n → Bool) (step : ℕ) :
    weight_of_left_pan (permLift k σ') (Fin.cases b f') step =
      (if b = true ∧ k.val ≤ step then 1 else 0) +
      2 * (∑ j : Fin n, if f' j = true ∧ (k.succAbove (σ' j)).val ≤ step then 2 ^ j.1 else 0) := by
  simp only [weight_of_left_pan, Finset.sum_filter, Fin.sum_univ_succ, permLift_zero,
    permLift_succ, Fin.cases_zero, Fin.cases_succ, Fin.val_zero, pow_zero, Fin.val_succ,
    Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun j _ => ?_
  split_ifs
  · rw [pow_succ]; ring
  · simp

private lemma weight_right_lift {n : ℕ} (k : Fin (n + 1)) (σ' : Equiv.Perm (Fin n))
    (b : Bool) (f' : Fin n → Bool) (step : ℕ) :
    weight_of_right_pan (permLift k σ') (Fin.cases b f') step =
      (if b = false ∧ k.val ≤ step then 1 else 0) +
      2 * (∑ j : Fin n, if f' j = false ∧ (k.succAbove (σ' j)).val ≤ step then 2 ^ j.1 else 0) := by
  simp only [weight_of_right_pan, Finset.sum_filter, Fin.sum_univ_succ, permLift_zero,
    permLift_succ, Fin.cases_zero, Fin.cases_succ, Fin.val_zero, pow_zero, Fin.val_succ,
    Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun j _ => ?_
  split_ifs
  · rw [pow_succ]; ring
  · simp

private lemma is_valid_lift_iff {n : ℕ} (k : Fin (n + 1)) (σ' : Equiv.Perm (Fin n))
    (b : Bool) (f' : Fin n → Bool) :
    is_valid_placement (permLift k σ') (Fin.cases b f') ↔
      is_valid_placement σ' f' ∧ ¬ (k = 0 ∧ b = false) := by
  constructor
  · intro hvalid
    refine ⟨?_, ?_⟩
    · intro step'
      by_cases hlt : step'.val < k.val
      · let step : Fin (n + 1) := ⟨step'.val, by omega⟩
        have hstep := hvalid step
        rw [weight_right_lift, weight_left_lift] at hstep
        have hnk : ¬ k.val ≤ step.val := by dsimp [step]; omega
        simp only [hnk, and_false, ↓reduceIte, zero_add] at hstep
        have hconvL :
            (∑ j : Fin n, if f' j = true ∧ (k.succAbove (σ' j)).val ≤ step.val then 2 ^ j.1 else 0) =
              weight_of_left_pan σ' f' step'.val := by
          simp only [weight_of_left_pan, Finset.sum_filter]
          refine Finset.sum_congr rfl fun j _ => ?_
          exact if_congr
            (and_congr_right fun _ => succAbove_val_le_iff_of_lt k (σ' j) step.val (by dsimp [step]; omega))
            rfl rfl
        have hconvR :
            (∑ j : Fin n, if f' j = false ∧ (k.succAbove (σ' j)).val ≤ step.val then 2 ^ j.1 else 0) =
              weight_of_right_pan σ' f' step'.val := by
          simp only [weight_of_right_pan, Finset.sum_filter]
          refine Finset.sum_congr rfl fun j _ => ?_
          exact if_congr
            (and_congr_right fun _ => succAbove_val_le_iff_of_lt k (σ' j) step.val (by dsimp [step]; omega))
            rfl rfl
        rw [hconvL, hconvR] at hstep
        omega
      · let step : Fin (n + 1) := ⟨step'.val + 1, by omega⟩
        have hstep := hvalid step
        rw [weight_right_lift, weight_left_lift] at hstep
        have hle_k : k.val ≤ step.val := by dsimp [step]; omega
        have hconvL :
            (∑ j : Fin n, if f' j = true ∧ (k.succAbove (σ' j)).val ≤ step.val then 2 ^ j.1 else 0) =
              weight_of_left_pan σ' f' step'.val := by
          simp only [weight_of_left_pan, Finset.sum_filter]
          refine Finset.sum_congr rfl fun j _ => ?_
          exact if_congr
            (and_congr_right fun _ =>
              succAbove_val_le_iff_of_le k (σ' j) step.val hle_k (by dsimp [step]; omega))
            rfl rfl
        have hconvR :
            (∑ j : Fin n, if f' j = false ∧ (k.succAbove (σ' j)).val ≤ step.val then 2 ^ j.1 else 0) =
              weight_of_right_pan σ' f' step'.val := by
          simp only [weight_of_right_pan, Finset.sum_filter]
          refine Finset.sum_congr rfl fun j _ => ?_
          exact if_congr
            (and_congr_right fun _ =>
              succAbove_val_le_iff_of_le k (σ' j) step.val hle_k (by dsimp [step]; omega))
            rfl rfl
        rw [hconvL, hconvR] at hstep
        cases b <;> simp [hle_k] at hstep <;> omega
    · rintro ⟨rfl, rfl⟩
      have h0 := hvalid 0
      rw [weight_right_lift, weight_left_lift] at h0
      simp at h0
  · rintro ⟨hvalid', hnot0⟩ step
    rw [weight_right_lift, weight_left_lift]
    by_cases hlt : step.val < k.val
    · have hnk : ¬ k.val ≤ step.val := by omega
      simp only [hnk, and_false, ↓reduceIte, zero_add]
      let step' : Fin n := ⟨step.val, by omega⟩
      have hconvL :
          (∑ j : Fin n, if f' j = true ∧ (k.succAbove (σ' j)).val ≤ step.val then 2 ^ j.1 else 0) =
            weight_of_left_pan σ' f' step'.val := by
        simp only [weight_of_left_pan, Finset.sum_filter]
        refine Finset.sum_congr rfl fun j _ => ?_
        exact if_congr (and_congr_right fun _ => succAbove_val_le_iff_of_lt k (σ' j) step.val hlt)
          rfl rfl
      have hconvR :
          (∑ j : Fin n, if f' j = false ∧ (k.succAbove (σ' j)).val ≤ step.val then 2 ^ j.1 else 0) =
            weight_of_right_pan σ' f' step'.val := by
        simp only [weight_of_right_pan, Finset.sum_filter]
        refine Finset.sum_congr rfl fun j _ => ?_
        exact if_congr (and_congr_right fun _ => succAbove_val_le_iff_of_lt k (σ' j) step.val hlt)
          rfl rfl
      rw [hconvL, hconvR]
      have := hvalid' step'
      omega
    · have hle_k : k.val ≤ step.val := by omega
      by_cases hs0 : step.val = 0
      · have hk0 : k = 0 := Fin.ext (by simp only [Fin.val_zero]; omega)
        have hb : b = true := by
          cases hb' : b
          · exact absurd ⟨hk0, hb'⟩ hnot0
          · rfl
        simp [hb, hk0, hs0]
      · have hs1 : 1 ≤ step.val := by omega
        let step' : Fin n := ⟨step.val - 1, by omega⟩
        have hconvL :
            (∑ j : Fin n, if f' j = true ∧ (k.succAbove (σ' j)).val ≤ step.val then 2 ^ j.1 else 0) =
              weight_of_left_pan σ' f' step'.val := by
          simp only [weight_of_left_pan, Finset.sum_filter]
          refine Finset.sum_congr rfl fun j _ => ?_
          exact if_congr
            (and_congr_right fun _ => succAbove_val_le_iff_of_le k (σ' j) step.val hle_k hs1)
            rfl rfl
        have hconvR :
            (∑ j : Fin n, if f' j = false ∧ (k.succAbove (σ' j)).val ≤ step.val then 2 ^ j.1 else 0) =
              weight_of_right_pan σ' f' step'.val := by
          simp only [weight_of_right_pan, Finset.sum_filter]
          refine Finset.sum_congr rfl fun j _ => ?_
          exact if_congr
            (and_congr_right fun _ => succAbove_val_le_iff_of_le k (σ' j) step.val hle_k hs1)
            rfl rfl
        rw [hconvL, hconvR]
        have hle' := hvalid' step'
        have hne' := weights_ne_at_step σ' f' step'
        cases b <;> simp [hle_k] <;> omega

private lemma valid_placements_succ_card (n : ℕ) :
    (valid_placements (n + 1)).card = (2 * n + 1) * (valid_placements n).card := by
  let choices : Finset (Fin (n + 1) × Bool) :=
    (Finset.univ : Finset (Fin (n + 1) × Bool)).erase (0, false)
  have hchoices_card : choices.card = 2 * n + 1 := by
    rw [Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ, Fintype.card_prod,
      Fintype.card_fin, Fintype.card_bool]
    omega
  have hbij : (choices ×ˢ valid_placements n).card = (valid_placements (n + 1)).card := by
    refine Finset.card_bij
      (fun p _ => (permLift p.1.1 p.2.1, Fin.cases p.1.2 p.2.2)) ?_ ?_ ?_
    · rintro ⟨⟨k, b⟩, ⟨σ', f'⟩⟩ hp
      rcases Finset.mem_product.mp hp with ⟨hkb, hsf⟩
      have hnot0 : ¬ (k = 0 ∧ b = false) := by
        rintro ⟨rfl, rfl⟩
        exact (Finset.mem_erase.mp hkb).1 rfl
      have hval' : is_valid_placement σ' f' := (Finset.mem_filter.mp hsf).2
      refine Finset.mem_filter.mpr ⟨Finset.mem_product.mpr ⟨Finset.mem_univ _, Finset.mem_univ _⟩, ?_⟩
      exact (is_valid_lift_iff k σ' b f').mpr ⟨hval', hnot0⟩
    · rintro ⟨⟨k₁, b₁⟩, ⟨σ₁, f₁⟩⟩ _ ⟨⟨k₂, b₂⟩, ⟨σ₂, f₂⟩⟩ _ heq
      simp only [Prod.mk.injEq] at heq
      rcases heq with ⟨hσ, hf⟩
      have hk : k₁ = k₂ := by
        have h0 := congr_arg (fun τ => τ 0) hσ
        simpa [permLift_zero] using h0
      subst hk
      have hσ_eq : σ₁ = σ₂ := by
        apply Equiv.ext
        intro j
        have hj := congr_arg (fun τ => τ j.succ) hσ
        simp only [permLift_succ] at hj
        exact Fin.succAbove_right_injective hj
      have hb : b₁ = b₂ := by
        have h0 := congrFun hf 0
        simpa using h0
      have hf_eq : f₁ = f₂ := by
        funext j
        have hj := congrFun hf j.succ
        simpa using hj
      subst hσ_eq; subst hb; subst hf_eq
      rfl
    · rintro ⟨σ, f⟩ hsf
      have hvalid : is_valid_placement σ f := (Finset.mem_filter.mp hsf).2
      let k : Fin (n + 1) := σ 0
      let b : Bool := f 0
      let f' : Fin n → Bool := fun j => f j.succ
      have hex : ∀ j : Fin n, ∃ y : Fin n, k.succAbove y = σ j.succ := fun j =>
        exists_succAbove_eq_of_ne k (σ j.succ) (fun h => Fin.succ_ne_zero j (σ.injective h))
      classical
      let g : Fin n → Fin n := fun j => (hex j).choose
      have hg_spec : ∀ j : Fin n, k.succAbove (g j) = σ j.succ := fun j => (hex j).choose_spec
      have hg_inj : Function.Injective g := by
        intro i j hij
        have h1 : σ i.succ = σ j.succ := by
          rw [← hg_spec i, ← hg_spec j, hij]
        exact Fin.succ_injective _ (σ.injective h1)
      let σ' : Equiv.Perm (Fin n) :=
        Equiv.ofBijective g ((Fintype.bijective_iff_injective_and_card g).mpr ⟨hg_inj, rfl⟩)
      have hσ_eq : permLift k σ' = σ := by
        apply Equiv.ext
        intro i
        refine Fin.cases ?_ ?_ i
        · rfl
        · intro j
          simpa [permLift_succ, σ'] using hg_spec j
      have hf_eq : Fin.cases b f' = f := by
        funext i
        refine Fin.cases ?_ ?_ i
        · rfl
        · intro j; rfl
      rw [← hσ_eq, ← hf_eq, is_valid_lift_iff] at hvalid
      refine ⟨((k, b), (σ', f')), Finset.mem_product.mpr ⟨?_, ?_⟩, Prod.ext hσ_eq hf_eq⟩
      · refine Finset.mem_erase.mpr ⟨?_, Finset.mem_univ _⟩
        intro h
        exact hvalid.2 ⟨congr_arg Prod.fst h, congr_arg Prod.snd h⟩
      · exact Finset.mem_filter.mpr
          ⟨Finset.mem_product.mpr ⟨Finset.mem_univ _, Finset.mem_univ _⟩, hvalid.1⟩
  rw [← hbij, Finset.card_product, hchoices_card]

private lemma valid_placements_one_card : (valid_placements 1).card = 1 := by
  have heq : valid_placements 1 = {(Equiv.refl (Fin 1), fun _ => true)} := by
    ext ⟨σ, f⟩
    rw [Finset.mem_filter, Finset.mem_singleton, Prod.mk.injEq]
    have hmem : (σ, f) ∈ all_placements 1 :=
      Finset.mem_product.mpr ⟨Finset.mem_univ _, Finset.mem_univ _⟩
    simp only [hmem, true_and]
    constructor
    · intro hvalid
      have hσ : σ = Equiv.refl (Fin 1) := by
        apply Equiv.ext
        intro i
        fin_cases i
        exact Subsingleton.elim _ _
      have h0 := hvalid 0
      rw [hσ] at h0
      have hf0 : f 0 = true := by
        cases h : f 0
        · rw [weight_of_right_pan, weight_of_left_pan, Finset.sum_filter, Finset.sum_filter,
            Fin.sum_univ_one, Fin.sum_univ_one] at h0
          simp [h] at h0
        · rfl
      refine ⟨hσ, ?_⟩
      funext i
      fin_cases i
      exact hf0
    · rintro ⟨rfl, rfl⟩ step
      fin_cases step
      simp [weight_of_right_pan, weight_of_left_pan]
  rw [heq, Finset.card_singleton]

theorem imo_2011_p4 (n : ℕ) (hn : n > 0) :
    (valid_placements n).card = ((fun n => Nat.doubleFactorial (2 * n - 1)) : ℕ → ℕ ) n := by
  induction n with
  | zero => omega
  | succ k ih =>
    cases k with
    | zero =>
      exact valid_placements_one_card
    | succ m =>
      have hk : m + 1 > 0 := Nat.succ_pos m
      rw [valid_placements_succ_card (m + 1), ih hk]
      dsimp only
      have hidx : 2 * (m + 1 + 1) - 1 = (2 * (m + 1) - 1) + 2 := by omega
      rw [hidx]
      have hdf : Nat.doubleFactorial ((2 * (m + 1) - 1) + 2) =
          ((2 * (m + 1) - 1) + 2) * Nat.doubleFactorial (2 * (m + 1) - 1) := rfl
      rw [hdf]
      congr 1
