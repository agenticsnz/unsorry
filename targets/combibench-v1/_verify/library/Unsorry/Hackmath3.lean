import Mathlib

theorem hackmath_3 (sol : Finset ℕ)
    (h_sol : ∀ s, s ∈ sol ↔ 1000 ≤ s ∧ s ≤ 9999 ∧ (Nat.digits 10 s).toFinset = {3, 5, 8, 9}) :
    sol.card = ((24) : ℕ ) := by
  let ds : List ℕ := [3,5,8,9]
  have hrec (l : List ℕ) (hl : l ∈ ds.permutations.toFinset) :
      Nat.digits 10 (Nat.ofDigits 10 l) = l := by
    have hp := List.mem_permutations.mp (List.mem_toFinset.mp hl)
    have hd : ∀ x ∈ l, x < 10 ∧ x ≠ 0 := by
      intro x hx
      have hh := hp.mem_iff.mp hx
      simp [ds] at hh
      omega
    exact Nat.digits_ofDigits 10
      (by decide) l (fun x hx => (hd x hx).1) (fun h => (hd _ (List.getLast_mem h)).2)
  have he : sol = ds.permutations.toFinset.image (Nat.ofDigits 10) := by
    ext n
    rw [h_sol, Finset.mem_image]
    constructor
    · rintro ⟨_,hu,hd⟩
      refine ⟨Nat.digits 10 n, List.mem_toFinset.mpr (List.mem_permutations.mpr ?_),
        Nat.ofDigits_digits 10 n⟩
      have hsub : ds ⊆ Nat.digits 10 n := by
        intro x hx
        rw [← List.mem_toFinset, hd]
        simpa [ds] using hx
      have hlen := (Nat.digits_length_le_iff (k := 4) (by decide : 1 < 10) n).2
        (show n < 10 ^ 4 by omega)
      have hnd : ds.Nodup := by decide
      exact ((hnd.subperm hsub).perm_of_length_le hlen).symm
    · rintro ⟨l,hl,rfl⟩
      have hp := List.mem_permutations.mp (List.mem_toFinset.mp hl)
      have hr := hrec l hl
      have hlen : (Nat.digits 10 (Nat.ofDigits 10 l)).length = 4 := by
        rw [hr,hp.length_eq]
        rfl
      have lo := (Nat.lt_digits_length_iff (k := 3) (by decide : 1 < 10)
        (Nat.ofDigits 10 l)).1 (by omega)
      have up := (Nat.digits_length_le_iff (k := 4) (by decide : 1 < 10)
        (Nat.ofDigits 10 l)).1 hlen.le
      refine ⟨lo,by omega,?_⟩
      rw [hr]
      ext x
      simp [hp.mem_iff, ds]
  have hinj : Set.InjOn (Nat.ofDigits 10) (ds.permutations.toFinset : Set (List ℕ)) := by
    intro l hl k hk heq
    calc
      l = Nat.digits 10 (Nat.ofDigits 10 l) := (hrec l hl).symm
      _ = Nat.digits 10 (Nat.ofDigits 10 k) := congrArg (Nat.digits 10) heq
      _ = k := hrec k hk
  rw [he, Finset.card_image_of_injOn hinj,
    List.toFinset_card_of_nodup (List.nodup_permutations ds (by decide)),
    List.length_permutations]
  norm_num [ds, Nat.factorial]
