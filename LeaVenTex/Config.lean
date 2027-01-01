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

/-- Output format for warnings and errors emitted by the CLI. -/
inductive DiagnosticsFormat where
  /-- Human-readable text on stderr (the default). -/
  | text
  /-- Machine-readable JSON on stderr. -/
  | json
  deriving Repr, DecidableEq, Inhabited

/-- 1-based line and 0-based column position in a source file, matching Lean's `Position`. -/
structure SourcePos where
  line : Nat
  column : Nat
  deriving Repr, DecidableEq, Inhabited

/-- Half-open source range `[start, end)`. -/
structure SourceRange where
  «start» : SourcePos
  «end» : SourcePos
  deriving Repr, DecidableEq, Inhabited

/-- Severity level of a structured diagnostic. -/
inductive DiagnosticSeverity where
  | warning
  | error
  deriving Repr, DecidableEq, Inhabited

/-- A structured warning or error with optional file and source range. -/
structure Diagnostic where
  severity : DiagnosticSeverity
  message : String
  file : Option String := none
  range : Option SourceRange := none
  deriving Repr, DecidableEq, Inhabited

inductive BigOperatorLimitStyle where
  | auto
  | inline
  | display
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
  bigOperatorLimits : BigOperatorLimitStyle := .auto
  deriving Repr, Inhabited

end LeaVenTex
