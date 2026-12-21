/-! Sets: membership, subset, union, intersection, complement, image and range.

The stubs use the same constant names as Mathlib so the renderer can be tried
without importing Mathlib. -/

def Set (α : Type) : Type := α → Prop
def Set.Mem {α : Type} (x : α) (s : Set α) : Prop := s x
def Set.Subset {α : Type} (s t : Set α) : Prop := ∀ x, Set.Mem x s → Set.Mem x t
def Set.union {α : Type} (s t : Set α) : Set α := fun x => Set.Mem x s ∨ Set.Mem x t
def Set.inter {α : Type} (s t : Set α) : Set α := fun x => Set.Mem x s ∧ Set.Mem x t
def Set.compl {α : Type} (s : Set α) : Set α := fun x => ¬ Set.Mem x s
def Set.image {α β : Type} (f : α → β) (s : Set α) : Set β :=
  fun y => ∃ x, Set.Mem x s ∧ f x = y
def Set.range {α β : Type} (f : α → β) : Set β := fun y => ∃ x, f x = y

namespace LeaVenTexExamples

theorem mem_union (x : Nat) (s t : Set Nat) :
    Set.Mem x (Set.union s t) ↔ Set.Mem x s ∨ Set.Mem x t := Iff.rfl

theorem subset_union_left (s t : Set Nat) : Set.Subset s (Set.union s t) := by
  intro x hx
  exact Or.inl hx

theorem compl_mem (x : Nat) (s : Set Nat) :
    Set.Mem x (Set.compl s) ↔ ¬ Set.Mem x s := Iff.rfl

theorem image_range (f : Nat → Nat) (s : Set Nat) :
    Set.Subset (Set.image f s) (Set.range f) := by
  intro y hy
  rcases hy with ⟨x, _, rfl⟩
  exact ⟨x, rfl⟩

end LeaVenTexExamples
