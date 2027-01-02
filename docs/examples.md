# Notation examples

Self-contained files under `examples/` show the name-recognised renderers
and supported declaration forms in action without requiring Mathlib
([`examples/LibraryUsage.lean`](../examples/LibraryUsage.lean) shows
[using the library directly](library.md)):

| File | Family |
| --- | --- |
| [`examples/Sets.lean`](../examples/Sets.lean) | sets, membership, subset, union, complement, image, range |
| [`examples/Sums.lean`](../examples/Sums.lean) | finite sums, finite products, infinite sums |
| [`examples/Derivatives.lean`](../examples/Derivatives.lean) | `deriv` and `HasDerivAt` |
| [`examples/Integrals.lean`](../examples/Integrals.lean) | definite and Bochner integrals |
| [`examples/Matrices.lean`](../examples/Matrices.lean) | matrix types, multiplication, transpose, determinant |
| [`examples/InductiveStructures.lean`](../examples/InductiveStructures.lean) | inductive types, parameterised constructors, structures, classes, named instances |

Each file starts with local stubs that use the same constant names as Mathlib
(`Set.Mem`, `Finset.sum`, `deriv`, `intervalIntegral.integral`, `Matrix.det`,
...). The renderer dispatches on the constant name, so the examples work with
the pinned Lean toolchain and no external packages. The stubs are only there
to give Lean something to elaborate; the output comes from the elaborated
types.

Run any example with:

```sh
lake exe leaventex examples/Sets.lean --stdout
```

The declaration example uses `--definitions` because it contains no theorems:

```sh
lake exe leaventex examples/InductiveStructures.lean --definitions --stdout
```

All notation examples also compile to a PDF as standalone documents:

```sh
lake exe leaventex examples/Sets.lean --standalone -o Sets.tex
pdflatex -interaction=nonstopmode -halt-on-error Sets.tex
```

The expected rendered statements are listed below. `Tests.lean` checks every
one of them exactly when you run `lake exe render-tests`.

## Sets

| Theorem | Rendered statement |
| --- | --- |
| `mem_union` | `\forall\ x : \mathbb{N},\ s\ t : \mathcal{P}(\mathbb{N}),\ x \in s \cup t \leftrightarrow x \in s \lor x \in t` |
| `subset_union_left` | `\forall\ s\ t : \mathcal{P}(\mathbb{N}),\ s \subseteq s \cup t` |
| `compl_mem` | `\forall\ x : \mathbb{N},\ s : \mathcal{P}(\mathbb{N}),\ x \in s^{\complement} \leftrightarrow \neg x \in s` |
| `image_range` | `\forall\ f : \mathbb{N} \to \mathbb{N},\ s : \mathcal{P}(\mathbb{N}),\ f\,[\,s\,] \subseteq \mathrm{range}(f)` |

## Sums

| Theorem | Rendered statement |
| --- | --- |
| `sum_univ` | `\forall\ n : \mathbb{N},\ \sum_{k}\ k \cdot n = 0` |
| `sum_range` | `\forall\ n : \mathbb{N},\ \sum_{k=0}^{n-1}\ k = 0` |
| `sum_over` | `\forall\ s : \mathrm{Finset}\ \mathbb{N},\ \sum_{k \in s}\ k + 1 = 0` |
| `prod_range` | `\forall\ n : \mathbb{N},\ \prod_{k=0}^{n-1}\ k = 1` |
| `infinite_sum` | `\sum'_{k}\ k = 0` |

## Derivatives

| Theorem | Rendered statement |
| --- | --- |
| `deriv_square` | `\forall\ x : \mathbb{R},\ \mathrm{deriv}(\lambda y : \mathbb{R},\ y \cdot y)(x) = x \cdot x` |
| `hasDerivAt_square` | `\forall\ x : \mathbb{R},\ \mathrm{HasDerivAt}(\lambda y : \mathbb{R},\ y \cdot y, 2 \cdot x, x)` |

## Integrals

| Theorem | Rendered statement |
| --- | --- |
| `integral_square` | `\forall\ a\ b : \mathbb{R},\ \int_{a}^{b} x \cdot x\,dx = a \cdot a` |
| `integral_zero` | `\forall\ a : \mathbb{R},\ \int_{a}^{a} x \cdot x\,dx = a \cdot a` |
| `bochner_integral_square` | `\forall\ m : \mathbb{R},\ \int x \cdot x\,dm = m \cdot m` |

## Matrices

| Theorem | Rendered statement |
| --- | --- |
| `matrix_mul_type` | `\forall\ a : \mathrm{Mat}_{2 \times 3}(\mathbb{R}),\ b : \mathrm{Mat}_{3 \times 4}(\mathbb{R}),\ a \cdot b = a \cdot b` |
| `matrix_transpose` | `\forall\ a : \mathrm{Mat}_{2 \times 3}(\mathbb{R}),\ a^{\mathsf{T}} = a^{\mathsf{T}}` |
| `matrix_det` | `\forall\ a : \mathrm{Mat}_{2 \times 2}(\mathbb{R}),\ \det(a) = 0` |

## Notes on the stubs

- `examples/Sets.lean` defines `Set` as `α → Prop`, so `Set Nat` renders as
  `\mathcal{P}(\mathbb{N})` and `Set.image f s` as `f\,[\,s\,]`.
- `examples/Sums.lean` defines `Finset`, `Finset.univ`, `Finset.range`,
  `Finset.sum`, `Finset.prod` and `tsum`. `Finset.sum` over an arbitrary
  `Finset` renders with `\in`, while `Finset.univ` and `Finset.range` have
  their own forms.
- `examples/Derivatives.lean`, `examples/Integrals.lean` and
  `examples/Matrices.lean` use `abbrev Real : Type := Int` so arithmetic and
  numerals elaborate; the renderer still sees the constant name `Real` and
  emits `\mathbb{R}`. The theorems are tautologies over stub definitions, not
  mathematical facts about derivatives or integrals.
- Avoid naming a binder `μ` in examples compiled with pdfLaTeX: binder names
  are currently emitted verbatim in math mode. The Bochner example uses `m`
  for that reason.

See [rendering.md](rendering.md) for the full Lean-to-LaTeX table and
[getting-started.md](getting-started.md) for the first-run tutorial.
