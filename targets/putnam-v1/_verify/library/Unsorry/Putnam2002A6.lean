import Mathlib

section

open scoped Classical

open Filter Topology

private lemma reflectedSum (a b : ℕ) :
    2 * (∑ n ∈ Finset.Ico a b, 1 / (n : ℝ)) =
      ∑ n ∈ Finset.Ico a b, (1 / (n : ℝ) + 1 / ((↑(a + b - 1 - n : ℕ)) : ℝ)) := by
  rw [two_mul, Finset.sum_add_distrib]
  congr 1
  let r (n : ℕ) := a + b - 1 - n
  have hr (n) (hn : n ∈ Finset.Ico a b) : r n ∈ Finset.Ico a b := by
    simp only [Finset.mem_Ico, r] at *
    omega
  have hi (n) (hn : n ∈ Finset.Ico a b) : r (r n) = n := by
    rw [Finset.mem_Ico] at hn
    unfold r
    omega
  refine Finset.sum_nbij' r r hr hr hi hi fun n hn => ?_
  change 1 / (n : ℝ) = 1 / (↑(r (r n)) : ℝ)
  rw [hi n hn]

private lemma upperBlock {a : ℕ} (ha : 2 ≤ a) :
    (∑ n ∈ Finset.Ico a (2 * a), 1 / (n : ℝ)) ≤ 7 / 8 := by
  have ha' : 2 ≤ (a : ℝ) := by exact_mod_cast ha
  have ha0 : 0 < (a : ℝ) := by linarith
  suffices h : 2 * (∑ n ∈ Finset.Ico a (2 * a), 1 / (n : ℝ)) ≤ 7 / 4 by linarith
  rw [reflectedSum]
  calc
    _ ≤ ∑ _ ∈ Finset.Ico a (2 * a), 7 / (4 * (a : ℝ)) := by
      apply Finset.sum_le_sum
      intro n hn
      rw [Finset.mem_Ico] at hn
      let m := a + 2 * a - 1 - n
      have hm : a ≤ m := by unfold m; omega
      have e : (n : ℝ) + m + 1 = 3 * (a : ℝ) := by
        exact_mod_cast (show n + m + 1 = 3 * a by unfold m; omega)
      have hn' : (a : ℝ) ≤ n := by exact_mod_cast hn.1
      have hm' : (a : ℝ) ≤ m := by exact_mod_cast hm
      have n0 := ha0.trans_le hn'
      have m0 := ha0.trans_le hm'
      change 1 / (n : ℝ) + 1 / (m : ℝ) ≤ _
      field_simp
      nlinarith [mul_nonneg (sub_nonneg.mpr hn') (sub_nonneg.mpr hm'),
        congrArg (fun x : ℝ => (a : ℝ) * x) e]
    _ = _ := by
      rw [Finset.sum_const, Nat.card_Ico, show 2 * a - a = a by omega, nsmul_eq_mul]
      field_simp

private lemma lowerBlock {a b : ℕ} (ha : 0 < a) (hb : 3 ≤ b) :
    1 ≤ ∑ n ∈ Finset.Ico a (a * b), 1 / (n : ℝ) := by
  have ha0 : 0 < (a : ℝ) := by exact_mod_cast ha
  have h : 2 ≤ 2 * (∑ n ∈ Finset.Ico a (3 * a), 1 / (n : ℝ)) := by
    rw [reflectedSum]
    calc
      _ = ∑ _ ∈ Finset.Ico a (3 * a), 1 / (a : ℝ) := by
        rw [Finset.sum_const, Nat.card_Ico, show 3 * a - a = 2 * a by omega, nsmul_eq_mul]
        push_cast
        field_simp
      _ ≤ _ := by
        apply Finset.sum_le_sum
        intro n hn
        rw [Finset.mem_Ico] at hn
        let m := a + 3 * a - 1 - n
        have hm : 0 < m := by unfold m; omega
        have e : (n : ℝ) + m + 1 = 4 * (a : ℝ) := by
          exact_mod_cast (show n + m + 1 = 4 * a by unfold m; omega)
        have n0 : 0 < (n : ℝ) := by exact_mod_cast ha.trans_le hn.1
        have m0 : 0 < (m : ℝ) := by exact_mod_cast hm
        change _ ≤ 1 / (n : ℝ) + 1 / (m : ℝ)
        field_simp
        nlinarith [sq_nonneg ((n : ℝ) - m), congrArg (fun x : ℝ => ((n : ℝ) + m) * x) e]
  refine le_trans (b := ∑ n ∈ Finset.Ico a (3 * a), 1 / (n : ℝ)) (by linarith) ?_
  apply Finset.sum_le_sum_of_subset_of_nonneg
  · exact Finset.Ico_subset_Ico_right (by rw [mul_comm a]; exact Nat.mul_le_mul_right _ hb)
  · intros
    positivity

private lemma baseGrowth {b k : ℕ} (hb : 2 ≤ b) (hk : 2 ≤ k) : k + 1 < b ^ k := by
  induction k, hk using Nat.le_induction with
  | base => nlinarith
  | succ k _ ih =>
    rw [pow_succ]
    nlinarith

private noncomputable def partialSumD (g : ℕ → ℝ) (m : ℕ) :=
  ∑ n ∈ Finset.Ico 1 m, 1 / g n

private def digitRule (b : ℕ) (g : ℕ → ℝ) :=
  g 1 = 1 ∧ g 2 = 2 ∧ ∀ n ∈ Set.Ici 3, g n = n * g (Nat.digits b n).length

variable {b : ℕ} {g : ℕ → ℝ}

private lemma digitPos (hb : 2 ≤ b) (hg : digitRule b g) (n : ℕ) (hn : 1 ≤ n) :
    0 < g n := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    by_cases h : 3 ≤ n
    · have hlen : (Nat.digits b n).length ≤ n - 1 := by
        rw [Nat.digits_length_le_iff hb]
        simpa only [Nat.sub_add_cancel hn] using baseGrowth hb (show 2 ≤ n - 1 by omega)
      have hpos : 0 < (Nat.digits b n).length :=
        (Nat.lt_digits_length_iff hb n).mpr (by simpa using hn)
      rw [hg.2.2 n h]
      exact mul_pos (by positivity) (ih _ (by omega) hpos)
    · rcases show n = 1 ∨ n = 2 by omega with rfl | rfl
      · norm_num [hg.1]
      · norm_num [hg.2.1]

private lemma partialMonoD (hb : 2 ≤ b) (hg : digitRule b g) : Monotone (partialSumD g) := by
  intro i j hij
  exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.Ico_subset_Ico_right hij)
    (fun n hn _ => (one_div_pos.mpr (digitPos hb hg n (Finset.mem_Ico.mp hn).1)).le)

private lemma sumStepD (g : ℕ → ℝ) (k : ℕ) :
    partialSumD g (k + 2) = partialSumD g (k + 1) + 1 / g (k + 1) :=
  Finset.sum_Ico_succ_top (Nat.succ_pos k) _

private lemma blockStepD (hb : 2 ≤ b) (hg : digitRule b g) (k : ℕ) (hk : 3 ≤ b ^ k) :
    partialSumD g (b ^ (k + 1)) = partialSumD g (b ^ k) +
      (∑ n ∈ Finset.Ico (b ^ k) (b ^ k * b), 1 / (n : ℝ)) * (1 / g (k + 1)) := by
  have hl : b ^ k ≤ b ^ k * b := Nat.le_mul_of_pos_right _ (by omega)
  unfold partialSumD
  rw [pow_succ, ← Finset.sum_Ico_consecutive _ (show 1 ≤ b ^ k by omega) hl,
    Finset.sum_mul]
  congr 1
  refine Finset.sum_congr rfl fun n hn => ?_
  obtain ⟨h1, h2⟩ := Finset.mem_Ico.mp hn
  have h3 : k < (Nat.digits b n).length := (Nat.lt_digits_length_iff hb n).mpr h1
  have h4 : (Nat.digits b n).length ≤ k + 1 :=
    (Nat.digits_length_le_iff hb n).mpr (by rw [pow_succ]; exact h2)
  rw [hg.2.2 n (hk.trans h1), show (Nat.digits b n).length = k + 1 by omega,
    one_div, one_div, one_div, mul_inv]

private lemma binaryBound (hg : digitRule 2 g) :
    ∀ m : ℕ, partialSumD g m ≤ 8 * partialSumD g 4 := by
  have mono := partialMonoD (le_refl 2) hg
  have pos (n : ℕ) : 0 ≤ partialSumD g n := by
    simpa [partialSumD] using mono (Nat.zero_le n)
  have estimate (k : ℕ) (hk : 2 ≤ k) :
      partialSumD g (2 ^ k) ≤ partialSumD g 4 + 7 / 8 * partialSumD g (k + 1) := by
    induction k, hk using Nat.le_induction with
    | base =>
      norm_num
      linarith [pos 3]
    | succ k hk ih =>
      have hp : 3 ≤ 2 ^ k := by have := baseGrowth (le_refl 2) hk; omega
      rw [blockStepD (le_refl 2) hg k hp, sumStepD g k]
      have h := upperBlock (a := 2 ^ k) (by omega)
      rw [mul_comm 2 (2 ^ k)] at h
      have ht := one_div_pos.mpr (digitPos (le_refl 2) hg (k + 1) (by omega))
      linarith [mul_le_mul_of_nonneg_right h ht.le]
  have bound (k : ℕ) (hk : 2 ≤ k) : partialSumD g (2 ^ k) ≤ 8 * partialSumD g 4 := by
    induction k, hk using Nat.le_induction with
    | base =>
      norm_num
      linarith [pos 4]
    | succ k hk ih =>
      have hl : k + 2 ≤ 2 ^ k := baseGrowth (le_refl 2) hk
      linarith [estimate (k + 1) (by omega), mono hl]
  intro m
  have hm : m ≤ 2 ^ (m + 2) := by
    have := baseGrowth (le_refl 2) (show 2 ≤ m + 2 by omega)
    omega
  exact (mono hm).trans (bound _ (by omega))

private lemma largeBaseGap (hb : 3 ≤ b) (hg : digitRule b g) (k : ℕ) (hk : 1 ≤ k) :
    partialSumD g (k + 1) + 1 / 2 ≤ partialSumD g (b ^ k) := by
  have hb' : 2 ≤ b := by omega
  induction k, hk using Nat.le_induction with
  | base =>
    rw [pow_one]
    refine le_trans ?_ (partialMonoD hb' hg hb)
    rw [show 3 = 1 + 2 from rfl, sumStepD g 1, show 1 + 1 = 2 from rfl, hg.2.1]
  | succ k hk ih =>
    have hp : 3 ≤ b ^ k := hb.trans (Nat.le_self_pow (by omega) b)
    rw [blockStepD hb' hg k hp, sumStepD g k]
    have h := lowerBlock (a := b ^ k) (by omega) hb
    have ht := one_div_pos.mpr (digitPos hb' hg (k + 1) (by omega))
    linarith [mul_le_mul_of_nonneg_right h ht.le]

private lemma digitConvergence (hb : 2 ≤ b) (hg : digitRule b g) :
    (∃ L : ℝ, Tendsto (fun m : ℕ => ∑ n ∈ Finset.Icc 1 m, 1 / g n) atTop (𝓝 L)) ↔ b = 2 := by
  have hfun : (fun m : ℕ => ∑ n ∈ Finset.Icc 1 m, 1 / g n) =
      fun m => partialSumD g (m + 1) := by
    funext m
    unfold partialSumD
    rw [← Finset.Ico_succ_right_eq_Icc]
    rfl
  rw [hfun]
  have hm : Monotone (fun m : ℕ => partialSumD g (m + 1)) :=
    fun _ _ h => partialMonoD hb hg (Nat.succ_le_succ h)
  constructor
  · rintro ⟨L, hL⟩
    by_contra h
    have hlim : L + 1 / 2 ≤ L := by
      apply le_of_tendsto (hL.add_const (1 / 2))
      filter_upwards [eventually_ge_atTop 1] with k hk
      exact (largeBaseGap (by omega : 3 ≤ b) hg k hk).trans
        ((partialMonoD hb hg (Nat.le_succ _)).trans (hm.ge_of_tendsto hL _))
    linarith
  · rintro rfl
    refine ⟨_, tendsto_atTop_ciSup hm ?_⟩
    refine ⟨8 * partialSumD g 4, ?_⟩
    rintro _ ⟨m, rfl⟩
    exact binaryBound hg (m + 1)

end

open Nat Set Topology Filter
abbrev putnam_2002_a6_solution : Set ℕ := {2}

theorem putnam_2002_a6 (f : ℕ → ℕ → ℝ)
(hf : ∀ b : ℕ, f b 1 = 1 ∧ f b 2 = 2 ∧ ∀ n ∈ Ici 3, f b n = n * f b (Nat.digits b n).length)
: {b ∈ Ici 2 | ∃ L : ℝ, Tendsto (fun m : ℕ => ∑ n ∈ Finset.Icc 1 m, 1/(f b n)) atTop (𝓝 L)} = putnam_2002_a6_solution := by
  ext b
  change (2 ≤ b ∧ _) ↔ b = 2
  constructor
  · rintro ⟨hb, hl⟩
    exact (digitConvergence hb (show digitRule b (f b) from hf b)).mp hl
  · rintro rfl
    exact ⟨le_rfl, (digitConvergence le_rfl (show digitRule 2 (f 2) from hf 2)).mpr rfl⟩
