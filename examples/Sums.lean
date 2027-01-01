/-! Sums and products: finite sums over `Finset.univ`, `Finset.range` and an
arbitrary finset, a finite product, and an infinite sum.

The stubs use the same constant names as Mathlib so the renderer can be tried
without importing Mathlib. -/

def Finset (α : Type) : Type := α → Prop
def Finset.univ {α : Type} : Finset α := fun _ => True
def Finset.range (n : Nat) : Finset Nat := fun k => k < n
def Finset.sum {α : Type} (_s : Finset α) (_f : α → Nat) : Nat := 0
def Finset.prod {α : Type} (_s : Finset α) (_f : α → Nat) : Nat := 1
def tsum {α : Type} (_f : α → Nat) : Nat := 0

namespace LeaVenTexExamples

theorem sum_univ (n : Nat) :
    Finset.sum Finset.univ (fun k : Nat => k * n) = 0 := rfl

theorem sum_range (n : Nat) :
    Finset.sum (Finset.range n) (fun k : Nat => k) = 0 := rfl

theorem sum_over (s : Finset Nat) :
    Finset.sum s (fun k : Nat => k + 1) = 0 := rfl

theorem prod_range (n : Nat) :
    Finset.prod (Finset.range n) (fun k : Nat => k) = 1 := rfl

theorem infinite_sum :
    tsum (fun k : Nat => k) = 0 := rfl

theorem sum_multiple_binders :
    Finset.sum (Finset.range 0) (fun _ : Nat =>
      Finset.sum (Finset.range 0) (fun _ : Nat => 0)) = 0 := rfl

theorem prod_multiple_binders :
    Finset.prod (Finset.range 0) (fun _ : Nat =>
      Finset.prod (Finset.range 0) (fun _ : Nat => 1)) = 1 := rfl

end LeaVenTexExamples
