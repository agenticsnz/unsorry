import Mathlib

open Set

theorem putnam_1971_a1 (S : Set (ℤ × ℤ × ℤ))
(hS : S.ncard = 9)
(L : (ℤ × ℤ × ℤ) × (ℤ × ℤ × ℤ) → Set (ℝ × ℝ × ℝ))
(hL : L = fun ((a, b, c), (d, e, f)) =>
{(t*a + (1-t)*d, t*b + (1-t)*e, t*c + (1-t)*f) | t ∈ Ioo (0 : ℝ) 1})
: ∃ x y z : ℤ, ∃ P Q : ℤ × ℤ × ℤ, P ∈ S ∧ Q ∈ S ∧ P ≠ Q ∧ ((x : ℝ), (y : ℝ), (z : ℝ)) ∈ L (P, Q) := by
  let color : ℤ × ℤ × ℤ → Bool × Bool × Bool :=
    fun p => (decide (p.1 % 2 = 0),decide (p.2.1 % 2 = 0),decide (p.2.2 % 2 = 0))
  have hc : (Set.univ : Set (Bool × Bool × Bool)).ncard < S.ncard := by
    rw [hS, Set.ncard_univ, Nat.card_eq_fintype_card]
    decide
  obtain ⟨⟨a,b,c⟩,hp,⟨d,e,f⟩,hq,hne,hcol⟩ :=
    Set.exists_ne_map_eq_of_ncard_lt_of_maps_to hc (f := color)
      (fun _ _ => Set.mem_univ _)
  simp [color] at hcol
  have mid (i j : ℤ) (he : 2 ∣ i ↔ 2 ∣ j) :
      ((↑((i+j)/2) : ℝ)) = 1/2 * i + (1-1/2) * j := by
    have h : (2 : ℝ) * ↑((i+j)/2) = i + (j : ℝ) := by
      exact_mod_cast (show (2 : ℤ) * ((i+j)/2) = i+j by omega)
    linarith
  refine ⟨(a+d)/2,(b+e)/2,(c+f)/2,(a,b,c),(d,e,f),hp,hq,hne,?_⟩
  rw [hL]
  refine ⟨1/2,⟨by norm_num,by norm_num⟩,?_⟩
  rw [mid a d hcol.1,mid b e hcol.2.1,mid c f hcol.2.2]
