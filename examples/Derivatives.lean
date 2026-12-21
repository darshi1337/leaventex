/-! Derivatives: `deriv` and `HasDerivAt` with the same constant names as
Mathlib, over a stub `Real` that elaborates as `Int`. -/

abbrev Real : Type := Int
def deriv {α : Type} (f : α → α) (x : α) : α := f x
def HasDerivAt {α : Type} (_f : α → α) (_f' : α) (_x : α) : Prop := True

namespace LeaVenTexExamples

theorem deriv_square (x : Real) :
    deriv (fun y : Real => y * y) x = x * x := rfl

theorem hasDerivAt_square (x : Real) :
    HasDerivAt (fun y : Real => y * y) (2 * x) x := trivial

end LeaVenTexExamples
