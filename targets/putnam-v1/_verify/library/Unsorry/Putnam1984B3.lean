import Mathlib

open Topology Filter Nat
abbrev putnam_1984_b3_solution : Prop := True

theorem putnam_1984_b3 : (∀ (F : Type*) (_ : Fintype F), Fintype.card F ≥ 2 → (∃ mul : F → F → F, ∀ x y z : F, (mul x z = mul y z → x = y) ∧ (mul x (mul y z) ≠ mul (mul x y) z))) ↔ putnam_1984_b3_solution := by
  refine iff_true_intro ?_
  intro F inst hF
  have hrot (n : ℕ) (hn : n ≥ 2) (i : Fin n) : finRotate n i ≠ i := by
    cases n with
    | zero => omega
    | succ n =>
      rw [finRotate_succ_apply]
      intro he
      have hv := congrArg Fin.val he
      rw [Fin.val_add_one] at hv
      split at hv
      · rename_i hi
        rw [hi, Fin.val_last] at hv
        omega
      · omega
  let e := Fintype.equivFin F
  let f (x : F) := e.symm (finRotate _ (e x))
  have hf : Function.Injective f := by
    intro x y h
    exact e.injective ((finRotate _).injective (e.symm.injective h))
  have hne (x : F) : f x ≠ x := by
    intro h
    apply hrot _ hF (e x)
    simpa only [f, Equiv.apply_symm_apply] using congrArg e h
  exact ⟨fun x _ => f x, fun x _ _ => ⟨fun he => hf he, fun he => hne x (hf he).symm⟩⟩
