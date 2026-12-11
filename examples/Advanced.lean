namespace LeaVenTexAdvanced

/-! Dependent types, subtypes and function properties. -/

def compose3 (f g h : Nat → Nat) : Nat → Nat := f ∘ g ∘ h

theorem injective_example (f : Nat → Nat) (h : Function.Injective f) :
    Function.Injective f := h

theorem subtype_example : (⟨3, by decide⟩ : { n : Nat // n > 2 }).val = 3 := rfl

theorem sigma_example : (⟨0, 0⟩ : (Σ n : Nat, Fin (n + 1))).1 = 0 := rfl

theorem option_example : (some 3 : Option Nat) = some 3 := rfl

theorem sum_example : (Sum.inl 3 : Sum Nat Int) = Sum.inl 3 := rfl

theorem function_type_example (f : Nat → Nat → Nat) :
    (fun x y => f x y) = fun x y => f x y := rfl

end LeaVenTexAdvanced
