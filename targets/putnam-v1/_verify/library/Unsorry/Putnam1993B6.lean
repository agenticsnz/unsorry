import Mathlib

theorem putnam_1993_b6 (S : Fin 3 → ℕ)
(f : Fin 3 → Fin 3 → (Fin 3 → ℕ) → (Fin 3 → ℕ))
(Spos : ∀ i : Fin 3, S i > 0)
(hf : ∀ i j k : Fin 3, (i ≠ j ∧ i ≠ k ∧ j ≠ k) → ∀ S' : Fin 3 → ℕ, if S' i ≤ S' j then ((f i j S') i = 2 * S' i ∧ (f i j S') j = S' j - S' i ∧ (f i j S') k = S' k) else (f i j S' = S'))
: ∃ (Ss : ℕ → (Fin 3 → ℕ)) (N : ℕ), Ss 0 = S ∧ (∃ i : Fin 3, Ss N i = 0) ∧ (∀ n : Fin N, ∃ i j : Fin 3, i ≠ j ∧ f i j (Ss n) = Ss ((n : ℕ) + 1)) := by
  classical
  let reach (U : Fin 3 → ℕ) := ∃ (s : ℕ → Fin 3 → ℕ) (N : ℕ),
    s 0 = S ∧ s N = U ∧ ∀ m < N, ∃ i j, i ≠ j ∧ f i j (s m) = s (m+1)
  have init : reach S := ⟨fun _ => S, 0, rfl, rfl, by simp⟩
  have next (U) (hU : reach U) (i j) (e : i ≠ j) : reach (f i j U) := by
    obtain ⟨s,N,h₀,hN,h⟩ := hU
    refine ⟨fun m => if m ≤ N then s m else f i j U, N+1, by simpa using h₀, by simp, ?_⟩
    intro m hm
    by_cases em : m = N
    · subst m
      exact ⟨i,j,e,by simp [hN]⟩
    · simpa only [if_pos (by omega : m ≤ N), if_pos (by omega : m+1 ≤ N)] using h m (by omega)
  -- At each doubling use the low bit to choose which of the other two piles pays.
  -- The two budgets t and z together pay for exactly m doublings.
  have spend (i j k : Fin 3) (e : i ≠ j ∧ i ≠ k ∧ j ≠ k)
      (m t z : ℕ) (U : Fin 3 → ℕ) (hU : reach U) (budget : t+z+1 = 2^m)
      (ht : t * U i ≤ U j) (hz : z * U i ≤ U k) :
      ∃ V, reach V ∧ V j + t * U i = U j := by
    induction m generalizing t z U with
    | zero =>
      rw [pow_zero] at budget
      exact ⟨U,hU,by rw [show t=0 by omega]; simp⟩
    | succ m ih =>
      rw [pow_succ] at budget
      have rest : t/2 + z/2 + 1 = 2^m := by omega
      by_cases odd : t%2=1
      · have a : t/2 * (2*U i) + U i = t * U i := by
          calc
            _ = (2*(t/2)+1)*U i := by ring
            _ = _ := by rw [show 2*(t/2)+1=t by omega]
        have b : z/2 * (2*U i) = z * U i := by
          rw [← mul_assoc, show z/2 * 2 = z by omega]
        have g := hf i j k e U
        rw [if_pos (show U i ≤ U j by omega)] at g
        obtain ⟨V,hV,v⟩ := ih (t/2) (z/2) (f i j U) (next U hU i j e.1) rest
          (by rw [g.1,g.2.1]; omega) (by rw [g.1,g.2.2,b]; exact hz)
        rw [g.1,g.2.1] at v
        exact ⟨V,hV,by omega⟩
      · have a : t/2 * (2*U i) = t * U i := by
          rw [← mul_assoc, show t/2 * 2 = t by omega]
        have b : z/2 * (2*U i) + U i = z * U i := by
          calc
            _ = (2*(z/2)+1)*U i := by ring
            _ = _ := by rw [show 2*(z/2)+1=z by omega]
        have g := hf i k j ⟨e.2.1,e.1,e.2.2.symm⟩ U
        rw [if_pos (show U i ≤ U k by omega)] at g
        obtain ⟨V,hV,v⟩ := ih (t/2) (z/2) (f i k U) (next U hU i k e.2.1) rest
          (by rw [g.1,g.2.2,a]; exact ht) (by rw [g.1,g.2.1]; omega)
        rw [g.1,g.2.2,a] at v
        exact ⟨V,hV,v⟩
  -- Minimize a positive reachable pile. Paying the quotient from the
  -- smaller other pile leaves a strictly smaller remainder, necessarily zero.
  let P (x : ℕ) := ∃ U, reach U ∧ ∃ i, U i = x ∧ 0 < x
  have ex : ∃ x, P x := ⟨S 0,S,init,0,rfl,Spos 0⟩
  obtain ⟨U,hU,i,ei,px⟩ := Nat.find_spec ex
  have pos : 0 < U i := by omega
  have other : ∃ j k : Fin 3, (i ≠ j ∧ i ≠ k ∧ j ≠ k) ∧ U j ≤ U k := by
    have triple : ∃ j k : Fin 3, i ≠ j ∧ i ≠ k ∧ j ≠ k := by
      fin_cases i
      · exact ⟨1,2,by decide⟩
      · exact ⟨2,0,by decide⟩
      · exact ⟨0,1,by decide⟩
    obtain ⟨j,k,g⟩ := triple
    rcases le_total (U j) (U k) with l | l
    · exact ⟨j,k,g,l⟩
    · exact ⟨k,j,⟨g.2.1,g.1,g.2.2.symm⟩,l⟩
  obtain ⟨j,k,e,hjk⟩ := other
  have done : ∃ V, reach V ∧ V j = 0 := by
    by_cases h : U j = 0
    · exact ⟨U,hU,h⟩
    have ge : U i ≤ U j := by
      rw [ei]
      exact Nat.find_min' ex ⟨U,hU,j,rfl,Nat.pos_of_ne_zero h⟩
    let t := U j / U i
    have pt : 0 < t := Nat.div_pos ge pos
    let m := Nat.log 2 t + 1
    have a : t < 2^m := Nat.lt_pow_succ_log_self (by decide) _
    have b : 2^m ≤ 2*t := by
      unfold m
      rw [pow_succ, mul_comm]
      exact Nat.mul_le_mul_left _ (Nat.pow_log_le_self _ pt.ne')
    let z := 2^m - t - 1
    have ht : t * U i ≤ U j := Nat.div_mul_le_self _ _
    have hz := (Nat.mul_le_mul_right (U i) (show z ≤ t by unfold z; omega)).trans (ht.trans hjk)
    obtain ⟨V,hV,hv⟩ := spend i j k e m t z U hU (by unfold z; omega) ht hz
    refine ⟨V,hV,?_⟩
    have small : V j < U i := by
      have rem : U j % U i + t * U i = U j := Nat.mod_add_div' _ _
      have := Nat.mod_lt (U j) pos
      omega
    by_contra! ne
    have := Nat.find_min' ex ⟨V,hV,j,rfl,Nat.pos_of_ne_zero ne⟩
    omega
  obtain ⟨V,⟨s,N,h₀,hN,h⟩,hv⟩ := done
  exact ⟨s,N,h₀,⟨j,by rw [hN,hv]⟩,fun m => h m m.isLt⟩
