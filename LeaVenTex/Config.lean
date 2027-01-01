namespace LeaVenTex

/-- What to do when the renderer meets a constant it does not know how to format. -/
inductive FallbackMode where
  /-- Render the constant by name, e.g. `\operatorname{Nat.factorial}(n)`, and warn. -/
  | name
  /-- Render a visible placeholder and warn. -/
  | placeholder
  /-- Treat the construct as an error and abort without writing output. -/
  | error
  deriving Repr, DecidableEq, Inhabited

/-- User-facing configuration shared by the CLI and the document builder. -/
structure Config where
  groupNamespaces : Bool := false
  fallback : FallbackMode := .name
  theoremsOnly : Bool := false
  includeDefinitions : Bool := false
  includeProofs : Bool := false
  standalone : Bool := false
  labels : Bool := true
  deriving Repr, Inhabited

end LeaVenTex
