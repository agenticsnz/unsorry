import Mathlib

open Nat
def f {m : ℕ} (n : Finset.Icc 1 m → ℤ) (x : Equiv.Perm (Finset.Icc 1 m)) : ℤ := ∑ i, x i * n i

private lemma sum_Icc_one_mul_two (m : ℕ) : 2 * (∑ j ∈ Finset.Icc 1 m, j) = m * (m + 1) := by
  induction m with
  | zero => simp
  | succ m ih =>
    have hIcc : Finset.Icc 1 (m + 1) = insert (m + 1) (Finset.Icc 1 m) := by
      ext x
      simp only [Finset.mem_Icc, Finset.mem_insert]
      omega
    have hnot : m + 1 ∉ Finset.Icc 1 m := by simp
    rw [hIcc, Finset.sum_insert hnot, mul_add, ih]
    ring

private lemma sum_range_mul_two (N : ℕ) : 2 * (∑ j ∈ Finset.range N, j) = N * (N - 1) := by
  induction N with
  | zero => simp
  | succ N ih =>
    rw [Finset.sum_range_succ, mul_add, ih]
    cases N with
    | zero => simp
    | succ k =>
      simp only [Nat.add_sub_cancel]
      ring

private lemma sum_perm_apply_eq {α : Type*} [Fintype α] [DecidableEq α] (g : α → ℤ) (i j : α) :
    ∑ a : Equiv.Perm α, g (a i) = ∑ a : Equiv.Perm α, g (a j) := by
  rw [← Equiv.sum_comp (Equiv.mulRight (Equiv.swap i j)) (fun a : Equiv.Perm α => g (a i))]
  refine Finset.sum_congr rfl fun a _ => ?_
  simp [Equiv.Perm.mul_apply]

theorem imo_2001_p4 (m : ℕ) (h_m_pos: m > 1) (h_m_odd: Odd m) (n : Finset.Icc 1 m → ℤ):
    ∃ a b : Equiv.Perm (Finset.Icc 1 m), a ≠ b ∧ ↑(m !) ∣ (f n a - f n b) := by
  by_contra hcontra
  push_neg at hcontra
  haveI : NeZero (m !) := ⟨Nat.factorial_ne_zero m⟩
  have hcard_Icc : Fintype.card (Finset.Icc 1 m) = m := by
    rw [Fintype.card_coe, Nat.card_Icc]
    omega
  have hcard_perm : Fintype.card (Equiv.Perm (Finset.Icc 1 m)) = m ! := by
    rw [Fintype.card_perm, hcard_Icc]
  let i₀ : Finset.Icc 1 m := ⟨1, Finset.mem_Icc.mpr ⟨le_refl 1, by omega⟩⟩
  let C : ℤ := ∑ a : Equiv.Perm (Finset.Icc 1 m), ((a i₀ : ℕ) : ℤ)
  have hC_eq : ∀ i : Finset.Icc 1 m,
      (∑ a : Equiv.Perm (Finset.Icc 1 m), ((a i : ℕ) : ℤ)) = C :=
    fun i => sum_perm_apply_eq (fun (x : Finset.Icc 1 m) => ((x : ℕ) : ℤ)) i i₀
  have hmC : (m : ℤ) * C = (m ! : ℤ) * (∑ j ∈ Finset.Icc 1 m, (j : ℤ)) := by
    have h1 : (m : ℤ) * C = ∑ _i : Finset.Icc 1 m, C := by
      rw [Finset.sum_const, Finset.card_univ, hcard_Icc, nsmul_eq_mul]
    rw [h1]
    have h2 : (∑ _i : Finset.Icc 1 m, C) =
        ∑ i : Finset.Icc 1 m, ∑ a : Equiv.Perm (Finset.Icc 1 m), ((a i : ℕ) : ℤ) :=
      Finset.sum_congr rfl fun i _ => (hC_eq i).symm
    rw [h2, Finset.sum_comm]
    have hinner : ∀ a : Equiv.Perm (Finset.Icc 1 m),
        (∑ i : Finset.Icc 1 m, ((a i : ℕ) : ℤ)) = ∑ j ∈ Finset.Icc 1 m, (j : ℤ) := by
      intro a
      rw [Equiv.sum_comp a (fun i : Finset.Icc 1 m => ((i : ℕ) : ℤ))]
      exact Finset.sum_coe_sort (Finset.Icc 1 m) (fun j : ℕ => (j : ℤ))
    simp_rw [hinner]
    rw [Finset.sum_const, Finset.card_univ, hcard_perm, nsmul_eq_mul]
  rcases h_m_odd with ⟨k, hk⟩
  have hsum_Icc_nat : ∑ j ∈ Finset.Icc 1 m, j = m * (k + 1) := by
    have h2 := sum_Icc_one_mul_two m
    have h3 : 2 * (∑ j ∈ Finset.Icc 1 m, j) = 2 * (m * (k + 1)) := by
      rw [h2, hk]
      ring
    omega
  have hsum_Icc_int : (∑ j ∈ Finset.Icc 1 m, (j : ℤ)) = (m : ℤ) * ((k + 1 : ℕ) : ℤ) := by
    rw [← Nat.cast_sum, hsum_Icc_nat, Nat.cast_mul]
  have hC : C = (m ! : ℤ) * ((k + 1 : ℕ) : ℤ) := by
    have hm_ne : (m : ℤ) ≠ 0 := Nat.cast_ne_zero.mpr (by omega)
    apply mul_left_cancel₀ hm_ne
    rw [hmC, hsum_Icc_int]
    ring
  have hsum_f : (∑ a : Equiv.Perm (Finset.Icc 1 m), f n a) =
      (m ! : ℤ) * (((k + 1 : ℕ) : ℤ) * ∑ i : Finset.Icc 1 m, n i) := by
    simp only [f]
    rw [Finset.sum_comm]
    have hterm : ∀ i : Finset.Icc 1 m,
        (∑ a : Equiv.Perm (Finset.Icc 1 m), ((a i : ℕ) : ℤ) * n i) = C * n i := by
      intro i
      rw [← Finset.sum_mul, hC_eq i]
    simp_rw [hterm]
    rw [← Finset.mul_sum, hC]
    ring
  let g : Equiv.Perm (Finset.Icc 1 m) → ZMod (m !) := fun a => (f n a : ZMod (m !))
  have hg_inj : Function.Injective g := by
    intro a b hab
    by_contra hne
    apply hcontra a b hne
    have hsub0 : ((f n a - f n b : ℤ) : ZMod (m !)) = 0 := by
      rw [Int.cast_sub, sub_eq_zero]
      exact hab
    rcases Int.natAbs_eq (f n a - f n b) with hz | hz
    · rw [hz, Int.cast_natCast] at hsub0
      rw [hz]
      exact Int.ofNat_dvd.mpr ((ZMod.natCast_eq_zero_iff _ (m !)).mp hsub0)
    · rw [hz, Int.cast_neg, Int.cast_natCast, neg_eq_zero] at hsub0
      rw [hz]
      exact dvd_neg.mpr (Int.ofNat_dvd.mpr ((ZMod.natCast_eq_zero_iff _ (m !)).mp hsub0))
  have hg_bij : Function.Bijective g :=
    (Fintype.bijective_iff_injective_and_card g).mpr ⟨hg_inj, by rw [hcard_perm, ZMod.card]⟩
  have hLHS : (∑ a : Equiv.Perm (Finset.Icc 1 m), g a) = 0 := by
    simp only [g]
    rw [← Int.cast_sum, hsum_f, Int.cast_mul, Int.cast_natCast, ZMod.natCast_self, zero_mul]
  have hsum_zmod : (∑ r : ZMod (m !), r) = 0 := by
    rw [← Equiv.sum_comp (Equiv.ofBijective g hg_bij) (fun r : ZMod (m !) => r)]
    exact hLHS
  let e : Fin (m !) → ZMod (m !) := fun i => (i.val : ZMod (m !))
  have he_inj : Function.Injective e := by
    intro i j hij
    rcases le_total i.val j.val with hle | hle
    · have h0 : ((j.val - i.val : ℕ) : ZMod (m !)) = 0 := by
        rw [Nat.cast_sub hle, sub_eq_zero]
        exact hij.symm
      rcases (ZMod.natCast_eq_zero_iff _ (m !)).mp h0 with ⟨q, hq⟩
      have hj := j.isLt
      have hq0 : q = 0 := by
        cases q with
        | zero => rfl
        | succ q' =>
          have hle' : m ! ≤ m ! * (q' + 1) := Nat.le_mul_of_pos_right _ (Nat.succ_pos q')
          omega
      subst hq0
      simp only [mul_zero] at hq
      exact Fin.ext (by omega)
    · have h0 : ((i.val - j.val : ℕ) : ZMod (m !)) = 0 := by
        rw [Nat.cast_sub hle, sub_eq_zero]
        exact hij
      rcases (ZMod.natCast_eq_zero_iff _ (m !)).mp h0 with ⟨q, hq⟩
      have hi := i.isLt
      have hq0 : q = 0 := by
        cases q with
        | zero => rfl
        | succ q' =>
          have hle' : m ! ≤ m ! * (q' + 1) := Nat.le_mul_of_pos_right _ (Nat.succ_pos q')
          omega
      subst hq0
      simp only [mul_zero] at hq
      exact Fin.ext (by omega)
  have he_bij : Function.Bijective e :=
    (Fintype.bijective_iff_injective_and_card e).mpr ⟨he_inj, by rw [Fintype.card_fin, ZMod.card]⟩
  have hsum_range0 : ((∑ j ∈ Finset.range (m !), j : ℕ) : ZMod (m !)) = 0 := by
    rw [← Fin.sum_univ_eq_sum_range (fun j => j) (m !), Nat.cast_sum]
    change (∑ i : Fin (m !), (Equiv.ofBijective e he_bij) i) = 0
    rw [Equiv.sum_comp (Equiv.ofBijective e he_bij) (fun r : ZMod (m !) => r)]
    exact hsum_zmod
  rcases (ZMod.natCast_eq_zero_iff _ (m !)).mp hsum_range0 with ⟨q, hq⟩
  have h2sum := sum_range_mul_two (m !)
  rw [hq] at h2sum
  have hmul : (m !) * ((m !) - 1) = (m !) * (2 * q) := by
    rw [← h2sum]
    ring
  have hsub1 : (m !) - 1 = 2 * q := Nat.eq_of_mul_eq_mul_left (Nat.factorial_pos m) hmul
  rcases Nat.dvd_factorial (by norm_num : 0 < 2) (by omega : 2 ≤ m) with ⟨t, ht⟩
  have hpos : 0 < m ! := Nat.factorial_pos m
  omega
