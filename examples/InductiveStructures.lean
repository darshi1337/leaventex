/-
Examples for declaration extraction:
* inductive types and their constructors
* structures and their fields
* classes and named instances
-/

inductive Shade where
  | light
  | dark

inductive Tree (α : Type) where
  | leaf (value : α)
  | branch (left right : Tree α)

structure Point where
  x : Int
  y : Int

class HasCode (α : Type) where
  code : α → Nat

instance natHasCode : HasCode Nat where
  code := fun n => n
