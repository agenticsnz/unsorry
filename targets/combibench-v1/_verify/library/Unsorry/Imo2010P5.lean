import Mathlib

structure Boxes where
  (B1 B2 B3 B4 B5 B6 : ℕ)
def op11 : Boxes → Boxes
  | ⟨b1, b2, b3, b4, b5, b6⟩ => ⟨b1 - 1, b2 + 2, b3, b4, b5, b6⟩
def op12 : Boxes → Boxes
  | ⟨b1, b2, b3, b4, b5, b6⟩ => ⟨b1, b2 - 1, b3 + 2, b4, b5, b6⟩
def op13 : Boxes → Boxes
  | ⟨b1, b2, b3, b4, b5, b6⟩ => ⟨b1, b2, b3 - 1, b4 + 2, b5, b6⟩
def op14 : Boxes → Boxes
  | ⟨b1, b2, b3, b4, b5, b6⟩ => ⟨b1, b2, b3, b4 - 1, b5 + 2, b6⟩
def op15 : Boxes → Boxes
  | ⟨b1, b2, b3, b4, b5, b6⟩ => ⟨b1, b2, b3, b4, b5 - 1, b6 + 2⟩
def op21 : Boxes → Boxes
  | ⟨b1, b2, b3, b4, b5, b6⟩ => ⟨b1 - 1, b3, b2, b4, b5, b6⟩
def op22 : Boxes → Boxes
  | ⟨b1, b2, b3, b4, b5, b6⟩ => ⟨b1, b2 - 1, b4, b3, b5, b6⟩
def op23 : Boxes → Boxes
  | ⟨b1, b2, b3, b4, b5, b6⟩ => ⟨b1, b2, b3 - 1, b5, b4, b6⟩
def op24 : Boxes → Boxes
  | ⟨b1, b2, b3, b4, b5, b6⟩ => ⟨b1, b2, b3, b4 - 1, b6, b5⟩
inductive OP
  | op11 | op12 | op13 | op14 | op15 | op21 | op22 | op23 | op24
def apply_op : OP → (Boxes → Boxes)
  | OP.op11 => op11
  | OP.op12 => op12
  | OP.op13 => op13
  | OP.op14 => op14
  | OP.op15 => op15
  | OP.op21 => op21
  | OP.op22 => op22
  | OP.op23 => op23
  | OP.op24 => op24
def init : Boxes := ⟨1, 1, 1, 1, 1, 1⟩

private def Reach (s t : Boxes) : Prop :=
  ∃ seq : List OP, (seq.map apply_op).foldl (· ∘ ·) id s = t

private lemma foldl_comp_apply (fs : List (Boxes → Boxes)) (g : Boxes → Boxes) (x : Boxes) :
    fs.foldl (· ∘ ·) g x = g (fs.foldl (· ∘ ·) id x) := by
  induction fs generalizing g with
  | nil => rfl
  | cons f rest ih =>
    simp only [List.foldl_cons]
    rw [ih (g ∘ f), ih (id ∘ f)]
    rfl

private lemma Reach.refl (s : Boxes) : Reach s s := ⟨[], rfl⟩

private lemma Reach.step (op : OP) (s : Boxes) : Reach s (apply_op op s) := ⟨[op], rfl⟩

private lemma Reach.trans {a b c : Boxes} (h1 : Reach a b) (h2 : Reach b c) : Reach a c := by
  rcases h1 with ⟨l1, hl1⟩
  rcases h2 with ⟨l2, hl2⟩
  refine ⟨l2 ++ l1, ?_⟩
  rw [List.map_append, List.foldl_append, foldl_comp_apply, hl1, hl2]

private lemma reach_op15 (b3 b4 x y : ℕ) :
    Reach ⟨0, 0, b3, b4, x, y⟩ ⟨0, 0, b3, b4, 0, y + 2 * x⟩ := by
  induction x generalizing y with
  | zero => exact Reach.refl _
  | succ x ih =>
    have h1 : Reach ⟨0, 0, b3, b4, x + 1, y⟩ ⟨0, 0, b3, b4, x, y + 2⟩ :=
      Reach.step OP.op15 ⟨0, 0, b3, b4, x + 1, y⟩
    have h2 : Reach ⟨0, 0, b3, b4, x, y + 2⟩ ⟨0, 0, b3, b4, 0, y + 2 + 2 * x⟩ := ih (y + 2)
    have heq : y + 2 + 2 * x = y + 2 * (x + 1) := by omega
    rw [heq] at h2
    exact h1.trans h2

private lemma reach_double (b3 k x : ℕ) :
    Reach ⟨0, 0, b3, k, x, 0⟩ ⟨0, 0, b3, 0, 2 ^ k * x, 0⟩ := by
  induction k generalizing x with
  | zero =>
    simpa [Nat.pow_zero, Nat.one_mul] using Reach.refl ⟨0, 0, b3, 0, x, 0⟩
  | succ k ih =>
    have h1 : Reach ⟨0, 0, b3, k + 1, x, 0⟩ ⟨0, 0, b3, k + 1, 0, 2 * x⟩ := by
      simpa [Nat.zero_add] using reach_op15 b3 (k + 1) x 0
    have h2 : Reach ⟨0, 0, b3, k + 1, 0, 2 * x⟩ ⟨0, 0, b3, k, 2 * x, 0⟩ :=
      Reach.step OP.op24 ⟨0, 0, b3, k + 1, 0, 2 * x⟩
    have h3 : Reach ⟨0, 0, b3, k, 2 * x, 0⟩ ⟨0, 0, b3, 0, 2 ^ k * (2 * x), 0⟩ := ih (2 * x)
    have heq : 2 ^ k * (2 * x) = 2 ^ (k + 1) * x := by
      rw [Nat.pow_succ, Nat.mul_assoc]
    rw [heq] at h3
    exact (h1.trans h2).trans h3

private lemma reach_exp (b3 k : ℕ) (hk : 1 ≤ k) :
    Reach ⟨0, 0, b3 + 1, k, 0, 0⟩ ⟨0, 0, b3, 2 ^ k, 0, 0⟩ := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero (by omega : k ≠ 0)
  have h1 : Reach ⟨0, 0, b3 + 1, m + 1, 0, 0⟩ ⟨0, 0, b3 + 1, m, 2, 0⟩ :=
    Reach.step OP.op14 ⟨0, 0, b3 + 1, m + 1, 0, 0⟩
  have h2 : Reach ⟨0, 0, b3 + 1, m, 2, 0⟩ ⟨0, 0, b3 + 1, 0, 2 ^ m * 2, 0⟩ :=
    reach_double (b3 + 1) m 2
  have h3 : Reach ⟨0, 0, b3 + 1, 0, 2 ^ m * 2, 0⟩ ⟨0, 0, b3, 2 ^ m * 2, 0, 0⟩ :=
    Reach.step OP.op23 ⟨0, 0, b3 + 1, 0, 2 ^ m * 2, 0⟩
  exact (h1.trans h2).trans h3

private lemma reach_burn_b4 (b3 d k : ℕ) :
    Reach ⟨0, 0, b3, k + d, 0, 0⟩ ⟨0, 0, b3, k, 0, 0⟩ := by
  induction d with
  | zero => exact Reach.refl _
  | succ d ih =>
    have h1 : Reach ⟨0, 0, b3, k + (d + 1), 0, 0⟩ ⟨0, 0, b3, k + d, 0, 0⟩ :=
      Reach.step OP.op24 ⟨0, 0, b3, k + (d + 1), 0, 0⟩
    exact h1.trans ih

private lemma reach_to_target (E M : ℕ) (hE : M ≤ E) (h_tower : Reach init ⟨0, 0, 1, E, 0, 0⟩) :
    Reach init ⟨0, 0, 0, 0, 0, 2 * M⟩ := by
  have h_burn : Reach ⟨0, 0, 1, E, 0, 0⟩ ⟨0, 0, 1, M, 0, 0⟩ := by
    have hsub : M + (E - M) = E := Nat.add_sub_of_le hE
    rw [← hsub]
    exact reach_burn_b4 1 (E - M) M
  have h_swap : Reach ⟨0, 0, 1, M, 0, 0⟩ ⟨0, 0, 0, 0, M, 0⟩ :=
    Reach.step OP.op23 ⟨0, 0, 1, M, 0, 0⟩
  have h_end : Reach ⟨0, 0, 0, 0, M, 0⟩ ⟨0, 0, 0, 0, 0, 2 * M⟩ := by
    simpa [Nat.zero_add] using reach_op15 0 0 M 0
  exact ((h_tower.trans h_burn).trans h_swap).trans h_end

private lemma reach_tower_five (k : ℕ) (hk : 1 ≤ k) :
    Reach ⟨0, 0, 6, k, 0, 0⟩ ⟨0, 0, 1, 2 ^ (2 ^ (2 ^ (2 ^ (2 ^ k)))), 0, 0⟩ := by
  have h1 := reach_exp 5 k hk
  have h2 := reach_exp 4 (2 ^ k) (Nat.one_le_pow k 2 (by decide))
  have h3 := reach_exp 3 (2 ^ (2 ^ k)) (Nat.one_le_pow (2 ^ k) 2 (by decide))
  have h4 := reach_exp 2 (2 ^ (2 ^ (2 ^ k))) (Nat.one_le_pow (2 ^ (2 ^ k)) 2 (by decide))
  have h5 := reach_exp 1 (2 ^ (2 ^ (2 ^ (2 ^ k)))) (Nat.one_le_pow (2 ^ (2 ^ (2 ^ k))) 2 (by decide))
  exact (((h1.trans h2).trans h3).trans h4).trans h5

private lemma reach_2010_pow (a b : ℕ) (ha : a = 2010) (hb : b = 3) :
    Reach init ⟨0, 0, 0, 0, 0, a ^ (a ^ a)⟩ := by
  have h_init : Reach init ⟨0, 0, 6, b, 0, 0⟩ := by
    rw [hb]
    exact ⟨[OP.op23, OP.op24, OP.op15, OP.op12, OP.op12, OP.op12, OP.op11], rfl⟩
  have h_tower : Reach init ⟨0, 0, 1, 2 ^ (2 ^ (2 ^ (2 ^ (2 ^ b)))), 0, 0⟩ :=
    h_init.trans (reach_tower_five b (by omega))
  have ha_pos : 0 < a := by omega
  have hA : 2 * (1005 * a ^ (a ^ a - 1)) = a ^ (a ^ a) := by
    have hpos : 1 ≤ a ^ a := Nat.one_le_pow a a ha_pos
    calc 2 * (1005 * a ^ (a ^ a - 1))
        = (2 * 1005) * a ^ (a ^ a - 1) := (Nat.mul_assoc 2 1005 _).symm
      _ = a * a ^ (a ^ a - 1) := by rw [show 2 * 1005 = 2010 from rfl, ← ha]
      _ = a ^ (a ^ a - 1) * a := Nat.mul_comm a _
      _ = a ^ (a ^ a - 1 + 1) := (Nat.pow_succ a (a ^ a - 1)).symm
      _ = a ^ (a ^ a) := by rw [Nat.sub_add_cancel hpos]
  have hle : 1005 * a ^ (a ^ a - 1) ≤ 2 ^ (2 ^ (2 ^ (2 ^ (2 ^ b)))) := by
    have h1 : a ≤ 2 ^ 11 := by omega
    have h2 : a ^ a ≤ 2 ^ (11 * a) := by
      calc a ^ a ≤ (2 ^ 11) ^ a := Nat.pow_le_pow_left h1 a
        _ = 2 ^ (11 * a) := (Nat.pow_mul 2 11 a).symm
    have h3 : 11 * a ^ a ≤ 2 ^ (4 + 11 * a) := by
      calc 11 * a ^ a ≤ 2 ^ 4 * 2 ^ (11 * a) := Nat.mul_le_mul (by decide) h2
        _ = 2 ^ (4 + 11 * a) := (Nat.pow_add 2 4 (11 * a)).symm
    have h4 : 4 + 11 * a ≤ 2 ^ (2 ^ (2 ^ b)) := by
      have h15 : 4 + 11 * a ≤ 2 ^ 15 := by omega
      have h256 : 15 ≤ 2 ^ (2 ^ b) := by rw [hb]; decide
      exact Nat.le_trans h15 (Nat.pow_le_pow_right (by decide) h256)
    have h5 : 11 * a ^ a ≤ 2 ^ (2 ^ (2 ^ (2 ^ b))) :=
      Nat.le_trans h3 (Nat.pow_le_pow_right (by decide) h4)
    have h6 : a ^ (a ^ a) ≤ 2 ^ (2 ^ (2 ^ (2 ^ (2 ^ b)))) := by
      calc a ^ (a ^ a) ≤ (2 ^ 11) ^ (a ^ a) := Nat.pow_le_pow_left h1 (a ^ a)
        _ = 2 ^ (11 * a ^ a) := (Nat.pow_mul 2 11 (a ^ a)).symm
        _ ≤ 2 ^ (2 ^ (2 ^ (2 ^ (2 ^ b)))) := Nat.pow_le_pow_right (by decide) h5
    have hhalf : 1005 * a ^ (a ^ a - 1) ≤ 2 * (1005 * a ^ (a ^ a - 1)) :=
      Nat.le_mul_of_pos_left _ (by decide)
    rw [hA] at hhalf
    exact Nat.le_trans hhalf h6
  have hres := reach_to_target _ _ hle h_tower
  rw [hA] at hres
  exact hres

theorem imo_2010_p5 : ((true) : Bool ) = (∃ seq : List OP,
    (seq.map apply_op).foldl (· ∘ ·) id init = ⟨0, 0, 0, 0, 0, 2010 ^ (2010 ^ 2010)⟩) := by
  refine propext ⟨fun _ => reach_2010_pow 2010 3 rfl rfl, fun _ => rfl⟩
