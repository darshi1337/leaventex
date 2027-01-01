/-! Integrals: a definite integral (`intervalIntegral.integral`) and a
Bochner integral (`MeasureTheory.integral`) with the same constant names as
Mathlib, over a stub `Real` that elaborates as `Int`. -/

abbrev Real : Type := Int
def intervalIntegral.integral {α : Type} (a _b : α) (f : α → α) : α := f a
def MeasureTheory.integral {α : Type} (m : α) (f : α → α) : α := f m

namespace LeaVenTexExamples

theorem integral_square (a b : Real) :
    intervalIntegral.integral a b (fun x : Real => x * x) = a * a := rfl

theorem integral_zero (a : Real) :
    intervalIntegral.integral a a (fun x : Real => x * x) = a * a := rfl

theorem bochner_integral_square (m : Real) :
    MeasureTheory.integral m (fun x : Real => x * x) = m * m := rfl

end LeaVenTexExamples
