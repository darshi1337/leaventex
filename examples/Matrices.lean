/-! Matrices: the `Matrix` type and `Matrix.mul`, `Matrix.transpose` and
`Matrix.det`, using the same constant names as Mathlib. -/

abbrev Real : Type := Int
def Matrix (_m _n : Nat) (_α : Type) : Type := Unit
def Matrix.mul {m n k : Nat} {α : Type} (_a : Matrix m n α) (_b : Matrix n k α) :
    Matrix m k α := ()
def Matrix.transpose {m n : Nat} {α : Type} (_a : Matrix m n α) : Matrix n m α := ()
def Matrix.det {n : Nat} (_a : Matrix n n Real) : Real := 0

namespace LeaVenTexExamples

theorem matrix_mul_type (a : Matrix 2 3 Real) (b : Matrix 3 4 Real) :
    Matrix.mul a b = Matrix.mul a b := rfl

theorem matrix_transpose (a : Matrix 2 3 Real) :
    Matrix.transpose a = Matrix.transpose a := rfl

theorem matrix_det (a : Matrix 2 2 Real) :
    Matrix.det a = 0 := rfl

end LeaVenTexExamples
