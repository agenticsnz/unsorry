import Mathlib

open Polynomial Filter Topology
abbrev putnam_1976_b2_solution : ℕ × Set (List (ℤ × ℤ)) := (8, {[(0, 0)], [(2, 0)], [(0, 1)], [(0, 2)], [(0, 3)], [(0, 4)], [(0, 5)], [(0, 6)]})

theorem putnam_1976_b2 (G : Type*) [Group G]
(A B : G)
(word : List (ℤ × ℤ) → G)
(hword : word = fun w : List (ℤ × ℤ) => (List.map (fun t : ℤ × ℤ => A^(t.1)*B^(t.2)) w).prod)
(hG : ∀ g : G, ∃ w : List (ℤ × ℤ), g = word w)
(hA : A^4 = 1 ∧ A^2 ≠ 1)
(hB : B^7 = 1 ∧ B ≠ 1)
(h1 : A*B*A^(-(1 : ℤ))*B = 1)
(S : Set G)
(hS : S = {g : G | ∃ C : G, C^2 = g})
: S.ncard = putnam_1976_b2_solution.1 ∧ S = {word w | w ∈ putnam_1976_b2_solution.2} := by
  classical
  haveI : Fact (Nat.Prime 7) := ⟨by decide⟩
  have ord : orderOf B = 7 := orderOf_eq_prime hB.1 hB.2
  have a4 : A^(4:ℤ) = 1 := by exact_mod_cast hA.1
  have a2 : A^(2:ℤ) = A^2 := by norm_cast
  have conj : A*B*A⁻¹ = B⁻¹ := by
    rw [zpow_neg, zpow_one, mul_eq_one_iff_eq_inv] at h1
    exact h1
  have flip (j : ℤ) : B^j * A = A * B^(-j) := by
    have h := congrArg (fun g : G => g^(-j)) conj
    change (A*B*A⁻¹)^(-j) = (B⁻¹)^(-j) at h
    rw [conj_zpow, inv_zpow, mul_inv_eq_iff_eq_mul, zpow_neg, inv_inv] at h
    rw [zpow_neg]
    exact h.symm
  have pass (j k : ℤ) : B^j * A^((2:ℤ)*k) = A^((2:ℤ)*k) * B^j := by
    have c : Commute (B^j) (A^2) := by
      change B^j * A^2 = A^2 * B^j
      rw [sq, ← mul_assoc, flip, mul_assoc, flip, neg_neg, mul_assoc]
    rw [zpow_mul, a2]
    exact (c.zpow_right k).eq
  have cross (j i : ℤ) :
      B^j * A^i = A^i * B^(if i%2=0 then j else -j) := by
    by_cases h : i%2=0
    · rw [if_pos h, show i=2*(i/2) by omega, pass]
    · rw [if_neg h, show i=2*(i/2)+1 by omega, zpow_add, zpow_one,
        ← mul_assoc, pass, mul_assoc, flip, mul_assoc]
  have combine (p q i j : ℤ) : A^p * B^q * (A^i * B^j) =
      A^(p+i) * B^((if i%2=0 then q else -q)+j) := by
    rw [← mul_assoc, mul_assoc (A^p), cross, zpow_add, zpow_add]
    simp only [mul_assoc]
  have normal (g : G) : ∃ i j : ℤ, g = A^i * B^j := by
    obtain ⟨w,rfl⟩ := hG g
    rw [hword]
    induction w with
    | nil => exact ⟨0,0, by simp⟩
    | cons t w ih =>
      obtain ⟨i,j,e⟩ := ih
      simp only [List.map_cons, List.prod_cons, e]
      exact ⟨_,_,combine _ _ i j⟩
  let f (k : Fin 7) := B^k.val
  have mem (j : ℤ) : B^j ∈ Set.range f := by
    refine ⟨⟨(j%7).toNat, by omega⟩, ?_⟩
    have e := zpow_mod_orderOf B j
    rw [ord] at e
    unfold f
    simp only [← zpow_natCast, Int.toNat_of_nonneg (Int.emod_nonneg j (by decide : (7:ℤ) ≠ 0))]
    exact e
  have desc : S = insert (A^2) (Set.range f) := by
    rw [hS]
    ext g
    constructor
    · rintro ⟨C,rfl⟩
      obtain ⟨i,j,rfl⟩ := normal C
      rw [sq (A^i * B^j), combine]
      by_cases h : i%2=0
      · rw [if_pos h, show i+i=4*(i/2) by omega, zpow_mul, a4, one_zpow, one_mul]
        exact Set.mem_insert_of_mem _ (mem _)
      · rw [if_neg h, neg_add_cancel, zpow_zero, mul_one, show i+i=4*(i/2)+2 by omega,
          zpow_add, zpow_mul, a4, one_zpow, one_mul, a2]
        exact Set.mem_insert _ _
    · rintro (rfl | ⟨k, rfl⟩)
      · exact ⟨A,rfl⟩
      · refine ⟨(B^4)^k.val, ?_⟩
        have e : (B^4)^2 = B := by
          rw [← pow_mul, show 4*2=7+1 by decide, pow_succ, hB.1, one_mul]
        rw [← pow_mul, Nat.mul_comm, pow_mul, e]
  have inj : Function.Injective f := by
    intro i j eq
    apply Fin.ext
    apply pow_injOn_Iio_orderOf (x := B) _ _ eq
    · exact show i.val < orderOf B by rw [ord]; exact i.isLt
    · exact show j.val < orderOf B by rw [ord]; exact j.isLt
  have off : A^2 ∉ Set.range f := by
    rintro ⟨k,eq⟩
    have e : (A^2)^7 = 1 := by
      rw [← eq]
      unfold f
      rw [← pow_mul, Nat.mul_comm, pow_mul, hB.1, one_pow]
    rw [← pow_mul, show 2*7=4*3+2 by decide, pow_add, pow_mul, hA.1, one_pow, one_mul] at e
    exact hA.2 e
  rw [desc]
  constructor
  · rw [Set.ncard_insert_of_notMem off, Set.ncard_range_of_injective inj, Nat.card_fin]
  · have enum : Set.range f = {1, B, B^2, B^3, B^4, B^5, B^6} := by
      ext g
      simp only [Set.mem_range, Fin.exists_fin_succ, f]
      norm_num
      simp only [eq_comm (a := g)]
    rw [enum, hword, Set.insert_comm (A^2) 1]
    change _ = (fun w : List (ℤ × ℤ) => (w.map (fun t => A^t.1 * B^t.2)).prod) ''
      putnam_1976_b2_solution.2
    simp only [Set.image_insert_eq, Set.image_singleton,
      List.map_cons, List.map_nil, List.prod_cons, List.prod_nil, zpow_zero, mul_one, one_mul, zpow_one]
    simp only [zpow_ofNat]
