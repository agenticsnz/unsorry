import Mathlib

open RingHom Set Nat Filter Topology

theorem putnam_1977_b6 {G : Type*}
[Group G]
(H : Subgroup G)
[Finite H]
(h : ℕ)
(h_def : h = Nat.card H)
(a : G)
(ha : ∀ x : H, (x*a)^3 = 1)
(P : Set G)
(hP : P = {g : G | ∃ xs : List H, (xs.length ≥ 1) ∧ g = (List.map (fun h : H => h*a) xs).prod})
: (Finite P) ∧ (P.ncard ≤ 3*h^2) := by
  have cube : a^3 = 1 := by simpa using ha 1
  have double (x : H) : (x : G)*a*((x : G)*a) = a⁻¹*(x : G)⁻¹ := by
    rw [← mul_inv_rev]
    apply eq_inv_of_mul_eq_one_left
    simpa only [_root_.pow_succ, pow_zero, one_mul] using ha x
  let form (t : Fin 3 × H × H) : G :=
    (t.2.1 : G) * a * (t.2.2 : G) * a^t.1.val
  have represent (xs : List H) :
      (xs.map (fun u : H => (u : G) * a)).prod ∈ Set.range form := by
    induction xs with
    | nil =>
      refine ⟨(2, 1, 1), ?_⟩
      change ((1 : H) : G) * a * ((1 : H) : G) * a^2 = 1
      simpa [_root_.pow_succ', pow_two, mul_assoc] using cube
    | cons x xs ih =>
      obtain ⟨⟨r, y, z⟩, e⟩ := ih
      let v : H := z⁻¹ * y
      have rotate : ∃ s : Fin 3, a^s.val = a * a^r.val := by
        fin_cases r
        · exact ⟨1, by simp⟩
        · exact ⟨2, by simp [pow_two]⟩
        · exact ⟨0, by simpa only [Fin.val_zero, pow_zero] using
              (show (1 : G) = a * a^2 by rw [← _root_.pow_succ', cube])⟩
      obtain ⟨s, hs⟩ := rotate
      rw [List.map_cons, List.prod_cons, ← e]
      refine ⟨(s, x * y⁻¹ * v, v), ?_⟩
      simp only [form, hs, Subgroup.coe_mul, Subgroup.coe_inv]
      calc
        _ = (x : G) * (y : G)⁻¹ * ((v : G)*a*((v : G)*a)) * a^r.val := by group
        _ = (x : G) * (y : G)⁻¹ * ((y : G)*a*((y : G)*a)) * (z : G) * a^r.val := by
          rw [double v, double y]
          simp only [v, Subgroup.coe_mul, Subgroup.coe_inv]
          group
        _ = _ := by group
  have inc : P ⊆ Set.range form := by
    rw [hP]
    rintro _ ⟨xs, _, rfl⟩
    exact represent xs
  refine ⟨Set.finite_coe_iff.mpr ((Set.finite_range form).subset inc), ?_⟩
  calc
    P.ncard ≤ (Set.range form).ncard := Set.ncard_le_ncard inc
    _ = (form '' Set.univ).ncard := by rw [Set.image_univ]
    _ ≤ (Set.univ : Set (Fin 3 × H × H)).ncard := Set.ncard_image_le
    _ = 3*h^2 := by rw [Set.ncard_univ, Nat.card_prod, Nat.card_fin, Nat.card_prod, h_def, sq]
