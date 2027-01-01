# Rendering reference

LeaVenTex renders the **elaborated type** of each selected declaration. The
renderer walks Lean's `Expr` and dispatches on the head constant's name, so the
table below lists the constant names that have a dedicated LaTeX rendering. Any
constant not listed falls back as described in
[Unknown constants and fallbacks](#unknown-constants-and-fallbacks).

The match is by name only. Constants such as `Set`, `Finset.sum`, `deriv` or
`intervalIntegral.integral` come from Mathlib in real projects; in a file
without Mathlib, a local definition with the same name renders the same way (the
test suite uses such stubs). Nothing here requires Mathlib to be imported.

Runnable examples for sets, sums, derivatives, integrals and matrices live in
`examples/` and are documented with their expected LaTeX in
[examples.md](examples.md).

## Types and sorts

| Lean construct | Emitted LaTeX | Notes |
| --- | --- | --- |
| `Sort 0` (`Prop`) | `\mathrm{Prop}` | |
| `Sort 1` (`Type`) | `\mathrm{Type}` | `Type u` becomes `\mathrm{Type}_{...}` |
| `Nat` | `\mathbb{N}` | |
| `Int` | `\mathbb{Z}` | |
| `Rat` | `\mathbb{Q}` | |
| `Real` | `\mathbb{R}` | |
| `Complex` | `\mathbb{C}` | |
| `Bool` | `\mathbb{B}` | |
| `String` | `\mathrm{String}` | |
| `Char` | `\mathrm{Char}` | |
| `Unit`, `PUnit` | `\mathbf{1}` | |
| `Empty` | `\emptyset` | |
| `True` | `\top` | |
| `False` | `\bot` | |
| `List α` | `\mathrm{List}\ α` | |
| `Option α` | `\mathrm{Option}\ α` | |
| `Array α` | `\mathrm{Array}\ α` | |
| `Multiset α` | `\mathrm{Multiset}\ α` | |
| `Finset α` | `\mathrm{Finset}\ α` | |
| `Set α` | `\mathcal{P}(α)` | |
| `Prod α β` (`α × β`) | `α \times β` | |
| `Sum α β` (`α ⊕ β`) | `α \oplus β` | |
| `Fin n` | `\mathrm{Fin}\ n` | |
| `Vector α n` | `\mathrm{Vector}\ α\ n` | |
| `Subtype` (`{x : α // p x}`) | `\{\, x : α \mid p x\,\}` | Binder name comes from the predicate lambda |
| `Sigma α p` / `PSigma α p` | `\Sigma\, x : α,\ p x` | Falls back if the predicate is not a lambda |
| `Matrix m n α` | `\mathrm{Mat}_{m \times n}(α)` | Fixed `Mat` notation, see gaps |

## Logic and relations

| Lean construct | Emitted LaTeX | Notes |
| --- | --- | --- |
| `Eq a b` | `a = b` | |
| `Ne a b` | `a \neq b` | |
| `HEq a b` | `a \simeq b` | |
| `And a b` | `a \land b` | Right-associative grouping |
| `Or a b` | `a \lor b` | Right-associative grouping |
| `Iff a b` | `a \leftrightarrow b` | |
| `Not (Eq a b)` | `a \neq b` | Negated equality is folded into `\neq` |
| `Not p` | `\neg p` | |
| `Exists (fun x : α => p)` | `\exists\ x : α,\ p` | |
| `ExistsUnique (fun x : α => p)` | `\exists!\ x : α,\ p` | |
| `LE.le`, `Nat.le`, `Int.le` | `a \le b` | |
| `LT.lt`, `Nat.lt`, `Int.lt` | `a < b` | |
| `GE.ge` | `a \ge b` | |
| `GT.gt` | `a > b` | |
| `Dvd.dvd` | `a \mid b` | |

## Arithmetic

| Lean construct | Emitted LaTeX | Notes |
| --- | --- | --- |
| `HAdd.hAdd`, `Nat.add`, `Int.add` | `a + b` | Left-associative grouping |
| `HSub.hSub`, `Nat.sub`, `Int.sub` | `a - b` | Left-associative grouping |
| `HMul.hMul`, `Nat.mul`, `Int.mul` | `a \cdot b` | Left-associative grouping |
| `HDiv.hDiv`, `Nat.div`, `Int.div` | `a / b` | Left-associative grouping |
| `HPow.hPow`, `Nat.pow` | `a^{b}` | Base is parenthesised when needed |
| `Neg.neg`, `Int.neg` | `-a` | |
| `OfNat.ofNat` | numeric literal | |
| `Nat.succ` | `\mathrm{succ}(n)` | |
| `Nat.cast`, `Int.cast`, `Rat.cast`, `NatCast.natCast`, `Coe.coe` | argument only | The cast itself is not shown |
| `List.append`, `HAppend.hAppend` | `a \mathbin{+\!\!+} b` | |

## Sets

| Lean construct | Emitted LaTeX | Notes |
| --- | --- | --- |
| `Membership.mem`, `Set.Mem` | `a \in s` | |
| `HasSubset.Subset`, `Set.Subset` | `s \subseteq t` | |
| `Union.union`, `Set.union` | `a \cup b` | |
| `Inter.inter`, `Set.inter` | `a \cap b` | |
| `SDiff.sdiff`, `Set.diff` | `a \setminus b` | |
| `Compl.compl`, `Set.compl` | `a^{\complement}` | |
| `Set.empty` | `\emptyset` | |
| `Set.univ` | `\mathrm{univ}` | |
| `Set.singleton` | `\{a\}` | |
| `Set.insert` | `\mathrm{insert}(a, s)` | |
| `Set.image` | `f\,[\,s\,]` | |
| `Set.range` | `\mathrm{range}(f)` | |

## Functions, pairs, lists and sums

| Lean construct | Emitted LaTeX | Notes |
| --- | --- | --- |
| `Function.comp` | `f \circ g` | Extra explicit arguments are applied afterwards |
| `Function.Injective` | `\mathrm{Injective}(f)` | |
| `Function.Surjective` | `\mathrm{Surjective}(f)` | |
| `Function.Bijective` | `\mathrm{Bijective}(f)` | |
| `id` | `\mathrm{id}` | |
| `Prod.mk` | `(a, b)` | |
| `Prod.fst` | `\mathrm{fst}(p)` | |
| `Prod.snd` | `\mathrm{snd}(p)` | |
| `Subtype.mk` | `\langle a, h\rangle` | |
| `Subtype.val` | `\mathrm{val}(a)` | |
| `Sigma.mk`, `PSigma.mk` | `\langle a, b\rangle` | |
| `Sigma.fst`, `PSigma.fst` | `\mathrm{fst}(a)` | |
| `Sigma.snd`, `PSigma.snd` | `\mathrm{snd}(a)` | |
| `of_decide_eq_true`, `decide` | `\mathrm{by\ decide}` | |
| `List.nil` | `[]` | |
| `List.cons` chain ending in `List.nil` | `[a, b, c]` | Only fully applied literals; see gaps |
| `List.length` | `|xs|` | |
| `List.map` | `\mathrm{map}(f, xs)` | |
| `List.reverse` | `\mathrm{reverse}(xs)` | |
| `Option.some` | `\mathrm{some}(a)` | |
| `Option.none` | `\mathrm{none}` | |
| `Sum.inl` | `\mathrm{inl}(a)` | |
| `Sum.inr` | `\mathrm{inr}(a)` | |

## Big operators, limits, derivatives and integrals

| Lean construct | Emitted LaTeX | Notes |
| --- | --- | --- |
| `Finset.sum` over `Finset.univ` | `\sum_{x} f` | `x` is the lambda binder |
| `Finset.sum` over `Finset.range n` | `\sum_{x=0}^{n-1} f` | Upper bound is rendered as `n-1` |
| `Finset.sum` over another set | `\sum_{x \in s} f` | |
| `Finset.sum` with a non-lambda function | `\sum_{s} f` | |
| `Finset.prod` | `\prod_{...}` | Same bound forms as `Finset.sum` |
| `tsum` | `\sum'_{x} f` | |
| `HasSum f a` | `\sum'_{x} f = a` | |
| `HasDerivAt f f' x` | `\mathrm{HasDerivAt}(f, f', x)` | |
| `deriv f` | `\mathrm{deriv}(f)` | Further explicit arguments are applied afterwards |
| `intervalIntegral.integral a b (fun x => body)` | `\int_{a}^{b} body\,dx` | Bounds come from the explicit arguments; the body and `dx` come from the lambda binder |
| `MeasureTheory.integral μ (fun x => body)` | `\int body\,dμ` | The measure is the differential; the body comes from the lambda binder |
| `Filter.Tendsto f l l'` | `\mathrm{Tendsto}(f, l, l')` | |
| `Matrix.mul` | `a \cdot b` | |
| `Matrix.transpose` | `a^{\mathsf{T}}` | Extra explicit arguments are applied afterwards |
| `Matrix.det` | `\det(a)` | Extra explicit arguments are applied afterwards |

## Binders, lambdas, `let`, `match` and projections

| Lean construct | Emitted LaTeX | Notes |
| --- | --- | --- |
| Dependent `∀ x : α, β` | `\forall\ x : α,\ β` | Consecutive binders with the same binder info and rendered type are grouped: `\forall\ a\ b : \mathbb{N},\ ...` |
| Implicit binder `{x : α}` | `\forall\ \{x : α\},\ ...` | |
| Strict implicit binder `⦃x : α⦄` | `\forall\ \{x : α\},\ ...` | Rendered like implicit |
| Instance binder `[x : α]` | `\forall\ [x : α],\ ...` | |
| Non-dependent arrow `α → β` | `\alpha \to \beta` | |
| Lambda `λ x : α, e` | `\lambda x : α,\ e` | |
| `let x : α := v; body` | `\mathrm{let}\ x : α := v\ \mathrm{in}\ body` | `have` renders the same way |
| `match x with \| p => e \| ...` | `\mathrm{match}\ x\ \mathrm{with}\ \begin{cases} p & \Rightarrow e \\ ... \end{cases}` | Several discriminants are separated by commas; needs `amsmath` |
| `let (a, b) := p; e` | as a `match` with one case | Lean elaborates it to a `match` |
| Named pattern `m@p` | `m@p` | |
| Projection `Proj i e` | `\mathrm{proj}_{i+1}(e)` | One-based index |
| Bound variable | binder display name | Falls back to `x_{i}` if the context has no name |
| Free variable | `\operatorname{name}` | |
| Metavariable | `?m_{name}` | |

Binder names that are not usable in LaTeX (`_`-prefixed names, `inst`, `this`,
or names containing `✝`) are replaced by a type-based fallback (`n` for `Nat`,
`z` for `Int`, `q` for `Rat`, `x` for `Real`/unknown, `z` for `Complex`, `b`
for `Bool`, `h` for `Prop`, `xs` for `List`, `s` for `Set`, `f` for
`Function`). Duplicate display names get a `_N` suffix. In a
`match` pattern, an unnamed variable that the case does not use renders as `\_`.

## Precedence and parentheses

Each `Rendered` value carries a precedence level; higher binds tighter.
Parentheses are inserted only when a child binds more loosely than its context,
except in tail positions such as the body of a quantifier, where an open-ended
construct extends to the end. A sum, product or integral body is parenthesized
when it is a `let`, `\lambda`, `match` or quantifier, so text after the big
operator cannot be read as part of the body.

| Level | Construct |
| --- | --- |
| 100 | atoms: variables, literals, `Prop`, `Type`, `\mathbb{N}`, ... |
| 90 | application `f(x, y)` |
| 80 | power `a^{b}` |
| 75 | function composition `\circ` |
| 70 | multiplication and division |
| 61 | negation |
| 60 | addition, subtraction, list append |
| 55 | union and intersection |
| 50 | relations: `=`, `\le`, `\in`, `\subseteq`, ... |
| 40 | `\neg` |
| 35 | `\land` |
| 30 | `\lor` |
| 20 | implication `\to` |
| 10 | `\leftrightarrow` |
| 5 | quantifiers `\forall`, `\exists` |
| 3 | `\lambda` and `\mathrm{let}` |
| 2 | `\mathrm{match}` |

Associativity is per operator (`+` and `\cdot` group left, `\to`, `\land`,
`\lor`, `\cup`, `\cap` and `++` group right, relations do not group). `Tests.lean`
compares exact strings, so a change to any of these rules is deliberate.

## Unknown constants and fallbacks

When a constant has no dedicated renderer:

- If it is a **local declaration** (a name in the set of declarations selected
  for output), it renders as `\operatorname{Full.Name}`, applied to its visible
  arguments as `\operatorname{Full.Name}(a, b)`, with no warning.
- Otherwise the configured `FallbackMode` applies:

| Mode | Output | Warning |
| --- | --- | --- |
| `name` (default) | `\operatorname{Full.Name}(a, b)` | yes, printed to stderr |
| `placeholder` | `\langle \operatorname{Full.Name} \rangle` | yes, printed to stderr |
| `error` | nothing is written; the CLI exits with code 3 | reported as an error |

String literals render as `\texttt{...}`; numeric literals render as-is. Text
and names escape LaTeX specials (`\`, `{`, `}`, `_`, `%`, `&`, `#`, `$`, `^`,
`~`) and common Greek letters.

## Document layout

By default, declarations are emitted in source order as a flat list. With
`--group-namespaces` (`cfg.groupNamespaces := true`), selected declarations are
grouped under `\section*{<namespace>}` headings:

- Groups appear in the order each namespace first occurs in the source.
- Reopened namespaces share one heading, and declarations keep their source
  order within each group.
- Declarations outside a namespace are emitted without a heading.
- Nested namespaces use their full prefix. For example, `Outer.Inner.fourth`
  appears under `\section*{Outer.Inner}`, not under separate `Outer` and
  `Inner` headings.

Namespace names are escaped for LaTeX text.

## Known gaps and limitations

- **No renderers for inductive types, structures, instances or classes.** Only
  `theorem`, `definition`/`abbrev`, `axiom` and `opaque` declarations are
  extracted; other commands are skipped.
- **`match h : x with`** has no dedicated renderer, because the output has no
  place for `h`. It reaches the fallback path as an unknown constant, such as
  `foo.match_1`.
- **Patterns use the same renderers as other terms.** `k + 1` renders as
  `\mathrm{succ}(k)`, and a constructor without a renderer, such as `true`,
  falls back with a warning.
- **Partially applied `List.cons`** (for example `List.cons x xs` where `xs` is
  a variable) is not collected into a list literal and falls back to unknown
  constant handling.
- **`--definitions` affects local names.** The local-name set is built from the
  declarations selected for output. In the default theorems-only mode, a theorem
  that mentions a `def` from the same file falls back (with a warning) unless
  `--definitions` is used.
- **Proofs are not typeset as mathematics.** `--include-proofs` puts the
  original source in a `lstlisting` (Unicode mapped to LaTeX escapes, unknown
  characters shown as `\texttt{U+XXXX}`) and appends a source appendix.
- **Fixed notation.** Matrix types always render as `\mathrm{Mat}_{m \times n}(α)`,
  and big operators are fixed to `\sum`/`\prod`/`\sum'`. Definite integrals take
  their differential name from the lambda binder (for example `x` becomes
  `\,dx`), while `MeasureTheory.integral` uses the rendered measure (for example
  `m` becomes `\,dm`). Unsupported integral argument shapes use the configured
  unknown-constant fallback.
- **Labels but no automatic cross-references.** Each declaration gets a stable
  `\label{leaventex:<kind>:<encoded name>}` (kind is `thm`, `def`, `ax` or `op`;
  dots stay and other non-alphanumeric characters become `_` plus a six-digit
  hex code point). Pass `--no-labels` to omit them. No `\ref` links are
  generated. By default declarations are emitted in source order without
  namespace grouping. Pass `--group-namespaces` to group them under namespace
  headings (see [Document layout](#document-layout)).
- **Name-based recognition.** A constant is rendered only if its fully
  qualified name matches a case in `knownConst`. Aliases, wrappers and Mathlib
  renames fall back unless a case is added.

To add a renderer, add a case to `knownConst` in `LeaVenTex/Render.lean` and an
exact-string test to `Tests.lean`. See [architecture.md](architecture.md) for the
module map.
