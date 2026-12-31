import Mathlib

open Filter Topology

theorem putnam_1994_b4 (matgcd : Matrix (Fin 2) (Fin 2) ℤ → ℤ)
(A : Matrix (Fin 2) (Fin 2) ℤ)
(d : ℕ → ℤ)
(hmatgcd : ∀ M, matgcd M = Int.gcd (Int.gcd (Int.gcd (M 0 0) (M 0 1)) (M 1 0)) (M 1 1))
(hA : A 0 0 = 3 ∧ A 0 1 = 2 ∧ A 1 0 = 4 ∧ A 1 1 = 3)
(hd : ∀ n ≥ 1, d n = matgcd (A ^ n - 1))
: Tendsto d atTop atTop := by
  obtain ⟨a00,a01,a10,a11⟩ := hA
  have shape (k : ℕ) : ∃ x y : ℤ,
      (A^k) 0 0 = x ∧ (A^k) 0 1 = y ∧ (A^k) 1 0 = 2*y ∧ (A^k) 1 1 = x ∧
      x^2 - 2*y^2 = 1 ∧ 1 ≤ x ∧ (k:ℤ) ≤ y := by
    induction k with
    | zero => exact ⟨1,0,by simp⟩
    | succ k ih =>
      obtain ⟨x,y,h00,h01,h10,h11,he,hx,hy⟩ := ih
      refine ⟨3*x+4*y,2*x+3*y,?_⟩
      simp only [pow_succ, Matrix.mul_apply, Fin.sum_univ_two,
        h00,h01,h10,h11,a00,a01,a10,a11, Nat.cast_succ]
      refine ⟨by ring,by ring,by ring,by ring,?_,by omega,by omega⟩
      linear_combination he
  have compare (M : Matrix (Fin 2) (Fin 2) ℤ) (b : ℤ) (hn : M 1 1 ≠ 0)
      (ha : b ∣ M 0 0) (hb : b ∣ M 0 1) (hc : b ∣ M 1 0) (he : b ∣ M 1 1) :
      b ≤ matgcd M := by
    rw [hmatgcd]
    exact Int.le_of_dvd (by exact_mod_cast Int.gcd_pos_of_ne_zero_right _ hn)
      (Int.dvd_coe_gcd (Int.dvd_coe_gcd (Int.dvd_coe_gcd ha hb) hc) he)
  refine tendsto_atTop.2 fun b => ?_
  obtain ⟨N,hN⟩ := exists_nat_ge b
  filter_upwards [eventually_ge_atTop (2*N+2)] with n hn
  rw [hd n (by omega)]
  let k := n/2
  have hkn : N+1 ≤ k := by unfold k; omega
  obtain ⟨x,y,h00,h01,h10,h11,he,hx,hy⟩ := shape k
  have yp : 0 < y := by omega
  have alt : n = k+k ∨ n = k+k+1 := by unfold k; omega
  rcases alt with hn' | hn'
  · -- All four entries are multiples of y.
    rw [hn',pow_add]
    apply le_trans (by omega : b ≤ y)
    apply compare
    all_goals simp only [Matrix.sub_apply,Matrix.one_apply,Matrix.mul_apply,
      Fin.sum_univ_two,h00,h01,h10,h11,Fin.zero_ne_one,(show (1:Fin 2) ≠ 0 by decide),if_true,if_false]
    · nlinarith
    · exact ⟨4*y,by linear_combination he⟩
    · exact ⟨2*x,by ring⟩
    · exact ⟨4*x,by ring⟩
    · exact ⟨4*y,by linear_combination he⟩
  · -- The odd case has the common factor x + 2y.
    rw [hn',pow_succ,pow_add]
    apply le_trans (by omega : b ≤ x+2*y)
    apply compare
    all_goals simp only [Matrix.sub_apply,Matrix.one_apply,Matrix.mul_apply,
      Fin.sum_univ_two,h00,h01,h10,h11,a00,a01,a10,a11,
      Fin.zero_ne_one,(show (1:Fin 2) ≠ 0 by decide),if_true,if_false]
    · nlinarith [mul_pos (by omega : 0 < x) yp]
    · exact ⟨2*(x+2*y),by linear_combination he⟩
    · exact ⟨2*(x+y),by ring⟩
    · exact ⟨4*(x+y),by ring⟩
    · exact ⟨2*(x+2*y),by linear_combination he⟩
