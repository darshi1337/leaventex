namespace LeaVenTexExamples

/-! Arithmetic and numeric expressions -/

theorem add_comm_example (a b : Nat) : a + b = b + a := by
  exact Nat.add_comm a b

theorem add_assoc_example (a b c : Nat) : a + b + c = a + (b + c) := by
  rw [Nat.add_assoc]

theorem mul_distrib_example (a b c : Nat) : a * (b + c) = a * b + a * c := by
  rw [Nat.mul_add]

theorem power_example (a b : Nat) : a ^ (b + 1) = a ^ b * a := by
  rw [Nat.pow_succ]

/-! Quantifiers and nested logic -/

theorem forall_example : ∀ n : Nat, n + 0 = n := fun n => Nat.add_zero n

theorem exists_example : ∃ n : Nat, n > 10 := ⟨11, by decide⟩

theorem nested_logic_example (P Q R : Prop) : (P → Q) → (Q → R) → P → R := by
  intro hpq hqr hp
  exact hqr (hpq hp)

theorem and_example (P Q : Prop) : P ∧ Q → P := fun h => h.1

theorem or_example (P Q : Prop) : P → P ∨ Q := fun hp => Or.inl hp

theorem iff_example (P : Prop) : P ↔ P := Iff.intro (fun h => h) (fun h => h)

theorem not_example (P : Prop) : P → ¬¬P := fun hp hn => hn hp

/-! Definitions and functions -/

def double (n : Nat) : Nat := n + n

theorem double_zero : double 0 = 0 := by rfl

theorem double_one : double 1 = 2 := by rfl

theorem compose_example (f g : Nat → Nat) (x : Nat) :
    Function.comp f g x = f (g x) := by rfl

/-! Lists, pairs and products -/

theorem list_length_example : List.length [1, 2, 3] = 3 := by rfl

theorem list_append_example : [1, 2] ++ [3] = [1, 2, 3] := by rfl

theorem pair_example : Prod.fst (1, 2) = 1 := by rfl

theorem product_type_example : (Nat × Nat) = (Nat × Nat) := rfl

end LeaVenTexExamples
