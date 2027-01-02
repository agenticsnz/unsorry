import Mathlib

open EuclideanGeometry Filter Topology Set

theorem putnam_1972_a1 (n : ℕ) (hn : n > 0)
    (fourAP : ℤ → ℤ → ℤ → ℤ → Prop)
    (hfourAP : ∀ n1 n2 n3 n4, fourAP n1 n2 n3 n4 ↔ n4-n3 = n3-n2 ∧ n3-n2 = n2-n1) :
    ¬ ∃ r : ℕ, r > 0 ∧ r + 3 ≤ n ∧ fourAP (n.choose r) (n.choose (r+1)) (n.choose (r+2)) (n.choose (r+3)) := by
  rintro ⟨r, hr, hnr, h⟩
  obtain ⟨h₁, h₂⟩ := (hfourAP _ _ _ _).mp h
  let C (k : ℕ) : ℤ := n.choose k
  let d := C (r + 1) - C r
  change C (r + 3) - C (r + 2) = C (r + 2) - C (r + 1) at h₁
  change C (r + 2) - C (r + 1) = d at h₂
  have hc₁ : C (r + 1) = C r + d := by dsimp [d]; ring
  have hc₂ : C (r + 2) = C r + 2 * d := by linarith
  have hc₃ : C (r + 3) = C r + 3 * d := by linarith
  have recC (k : ℕ) (hk : k ≤ n) :
      C (k + 1) * (k + (1 : ℤ)) = C k * (n - (k : ℤ)) := by
    have he := congrArg (fun v : ℕ => (v : ℤ)) (Nat.choose_succ_right_eq n k)
    simpa [C, Nat.cast_sub hk] using he
  have e₁ := recC r (by omega)
  have e₂ := recC (r + 1) (by omega)
  have e₃ := recC (r + 2) (by omega)
  rw [hc₁] at e₁
  rw [show r + 1 + 1 = r + 2 from rfl, hc₂, hc₁, Nat.cast_add, Nat.cast_one] at e₂
  rw [show r + 2 + 1 = r + 3 from rfl, hc₃, hc₂, Nat.cast_add, Nat.cast_ofNat] at e₃
  have hd : 4 * d = 0 := by linear_combination e₁ - 2 * e₂ + e₃
  have hd' : d = 0 := by omega
  rw [hd'] at e₁ e₂
  have hp : 0 < C r := by
    dsimp [C]
    rw [← Nat.sub_add_cancel (show 1 ≤ n from hn)]
    exact_mod_cast Nat.choose_pos (show r ≤ n - 1 + 1 by omega)
  linarith only [e₁, e₂, hp]
