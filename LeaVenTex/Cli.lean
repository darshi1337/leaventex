import LeaVenTex.Document
import LeaVenTex.Version

namespace LeaVenTex

open Lean

namespace Cli

structure CliOptions where
  input : Option String := none
  output : Option String := none
  cfg : Config := {}
  diagnostics : DiagnosticsFormat := .text
  stdout : Bool := false
  check : Bool := false
  help : Bool := false
  version : Bool := false

def helpText : String :=
  String.intercalate "\n" [
    "LeaVenTex - a Lean 4 to LaTeX converter",
    "",
    "Usage:",
    "  leaventex <input.lean> [options]",
    "  leaventex - [options]   Read Lean source from standard input (writes to stdout by default)",
    "",
    "Options:",
    "  -o, --output <file>     Write LaTeX to <file> (default: <input>.tex)",
    "      --stdout            Write LaTeX to standard output",
    "      --check             Parse and elaborate only; write no LaTeX",
    "      --theorems-only     Include only theorems (the default)",
    "      --definitions       Also include definitions, axioms and opaque declarations",
    "      --include-proofs    Include original Lean proofs and a source appendix",
    "      --standalone        Emit a complete document with preamble and \\begin{document}",
    "      --no-labels         Do not emit \\label for declarations",
    "      --big-operator-limits <style>  Big operator limits: auto, inline, display",
    "      --group-namespaces  Group declarations under namespace headings",
    "      --fallback <mode>   Unknown-constant policy: name (default), placeholder, error",
    "      --diagnostics <fmt> Diagnostics format: text (default), json",
    "  -V, --version           Print the version and exit",
    "  -h, --help              Show this help",
    "",
    "Exit codes:",
    "  0  success",
    "  1  usage error",
    "  2  Lean parse or elaboration error",
    "  3  rendering error (for example --fallback=error)",
    "  4  input/output error"
  ]

def parseFallback (s : String) : Except String FallbackMode :=
  match s with
  | "name" => .ok .name
  | "placeholder" => .ok .placeholder
  | "error" => .ok .error
  | _ => .error s!"unknown fallback mode '{s}' (expected name, placeholder or error)"

def parseDiagnostics (s : String) : Except String DiagnosticsFormat :=
  match s with
  | "text" => .ok .text
  | "json" => .ok .json
  | _ => .error s!"unknown diagnostics format '{s}' (expected text or json)"

def parseBigOperatorLimitStyle (s : String) : Except String BigOperatorLimitStyle :=
  match s with
  | "auto" => .ok .auto
  | "inline" => .ok .inline
  | "display" => .ok .display
  | _ => .error s!"unknown big operator limit style '{s}' (expected auto, inline or display)"

partial def parseArgs (args : List String) (opts : CliOptions) : Except String CliOptions :=
  match args with
  | [] => .ok opts
  | "--help" :: _ | "-h" :: _ => .ok { opts with help := true }
  | "--version" :: _ | "-V" :: _ => .ok { opts with version := true }
  | "-o" :: output :: rest | "--output" :: output :: rest =>
    parseArgs rest { opts with output := some output }
  | "-o" :: [] | "--output" :: [] =>
    .error "option -o/--output requires a file argument"
  | "--fallback" :: mode :: rest =>
    match parseFallback mode with
    | .ok m => parseArgs rest { opts with cfg := { opts.cfg with fallback := m } }
    | .error e => .error e
  | "--fallback" :: [] =>
    .error "option --fallback requires a mode argument"
  | "--diagnostics" :: fmt :: rest =>
    match parseDiagnostics fmt with
    | .ok d => parseArgs rest { opts with diagnostics := d }
    | .error e => .error e
  | "--diagnostics" :: [] =>
    .error "option --diagnostics requires a format argument"
  | "--big-operator-limits" :: style :: rest =>
    match parseBigOperatorLimitStyle style with
    | .ok s =>
      parseArgs rest {
        opts with cfg := { opts.cfg with bigOperatorLimits := s }
      }
    | .error e => .error e
  | "--big-operator-limits" :: [] =>
    .error "option --big-operator-limits requires a style argument"
  | arg :: rest =>
    if arg == "--theorems-only" then
      parseArgs rest { opts with cfg := { opts.cfg with theoremsOnly := true } }
    else if arg == "--definitions" then
      parseArgs rest { opts with cfg := { opts.cfg with includeDefinitions := true } }
    else if arg == "--include-proofs" then
      parseArgs rest { opts with cfg := { opts.cfg with includeProofs := true } }
    else if arg == "--standalone" then
      parseArgs rest { opts with cfg := { opts.cfg with standalone := true } }
    else if arg == "--no-labels" then
      parseArgs rest { opts with cfg := { opts.cfg with labels := false } }
    else if arg == "--group-namespaces" then
      parseArgs rest { opts with cfg := { opts.cfg with groupNamespaces := true } }
    else if arg == "--stdout" then
      parseArgs rest { opts with stdout := true }
    else if arg == "--check" then
      parseArgs rest { opts with check := true }
    else if arg.startsWith "--fallback=" then
      let mode := (arg.drop "--fallback=".length).copy
      match parseFallback mode with
      | .ok m => parseArgs rest { opts with cfg := { opts.cfg with fallback := m } }
      | .error e => .error e
    else if arg.startsWith "--big-operator-limits=" then
      let style := (arg.drop "--big-operator-limits=".length).copy
      match parseBigOperatorLimitStyle style with
      | .ok s =>
        parseArgs rest {
          opts with cfg := { opts.cfg with bigOperatorLimits := s }
        }
      | .error e => .error e
    else if arg.startsWith "--diagnostics=" then
      let fmt := (arg.drop "--diagnostics=".length).copy
      match parseDiagnostics fmt with
      | .ok d => parseArgs rest { opts with diagnostics := d }
      | .error e => .error e
    else if arg.startsWith "-" && arg != "-" then
      .error s!"unknown option '{arg}'"
    else
      match opts.input with
      | some _ => .error "more than one input file was given"
      | none => parseArgs rest { opts with input := some arg }

def defaultOutput (input : String) : String :=
  let base :=
    if input.endsWith ".lean" then
      (input.take (input.length - 5)).copy
    else
      input
  base ++ ".tex"

def printWarnings (warnings : Array Warning) : IO Unit := do
  for w in warnings do
    let decl := match w.declName with
      | some n => s!" [{n}]"
      | none => ""
    IO.eprintln s!"warning{decl}: {w.message}"

def sourcePosToJson (p : SourcePos) : Json :=
  Json.mkObj [
    ("line", Json.num p.line),
    ("column", Json.num p.column)
  ]

def sourceRangeToJson (r : SourceRange) : Json :=
  Json.mkObj [
    ("start", sourcePosToJson r.start),
    ("end", sourcePosToJson r.end)
  ]

def diagnosticToJson (d : Diagnostic) : Json :=
  let sev := match d.severity with
    | .warning => "warning"
    | .error => "error"
  let fileJson := match d.file with
    | some f => Json.str f
    | none => Json.null
  let rangeJson := match d.range with
    | some r => sourceRangeToJson r
    | none => Json.null
  Json.mkObj [
    ("severity", Json.str sev),
    ("message", Json.str d.message),
    ("file", fileJson),
    ("range", rangeJson)
  ]

def diagnosticsToJson (diags : Array Diagnostic) : String :=
  let obj := Json.mkObj [
    ("version", Json.num 1),
    ("diagnostics", Json.arr (diags.map diagnosticToJson))
  ]
  obj.pretty

partial def diagnosticsFormatFromArgs (args : List String) (acc : DiagnosticsFormat := .text) :
    DiagnosticsFormat :=
  match args with
  | [] => acc
  | "--diagnostics" :: fmt :: rest =>
    match parseDiagnostics fmt with
    | .ok d => diagnosticsFormatFromArgs rest d
    | .error _ => diagnosticsFormatFromArgs rest acc
  | arg :: rest =>
    if arg.startsWith "--diagnostics=" then
      match parseDiagnostics (arg.drop "--diagnostics=".length).copy with
      | .ok d => diagnosticsFormatFromArgs rest d
      | .error _ => diagnosticsFormatFromArgs rest acc
    else
      diagnosticsFormatFromArgs rest acc

unsafe def main (args : List String) : IO UInt32 := do
  match parseArgs args {} with
  | .error message =>
    if diagnosticsFormatFromArgs args == .json then
      IO.eprintln (diagnosticsToJson #[{ severity := .error, message := message }])
    else
      IO.eprintln s!"error: {message}\n"
      IO.eprintln helpText
    return 1
  | .ok opts =>
    if opts.help then
      IO.println helpText
      return 0
    else if opts.version then
      IO.println s!"leaventex {version}"
      return 0
    else
      let isJson := opts.diagnostics == .json
      match opts.input with
      | none =>
        if isJson then
          IO.eprintln (diagnosticsToJson #[{ severity := .error, message := "no input file was given" }])
        else
          IO.eprintln "error: no input file was given\n"
          IO.eprintln helpText
        return 1
      | some inputPath =>
        let fromStdin := inputPath == "-"
        let sourceName := if fromStdin then "(stdin)" else inputPath
        let contents? ←
          try
            if fromStdin then
              let stdin ← IO.getStdin
              let contents ← stdin.readToEnd
              pure (some contents)
            else
              let contents ← IO.FS.readFile (System.FilePath.mk inputPath)
              pure (some contents)
          catch e =>
            if isJson then
              IO.eprintln (diagnosticsToJson #[{
                severity := .error
                message := s!"cannot read '{sourceName}': {e}"
                file := some sourceName
              }])
            else
              IO.eprintln s!"error: cannot read '{sourceName}': {e}"
            pure none
        let some contents := contents?
          | return 4
        initSearchPath (← findSysroot)
        enableInitializersExecution
        let result? ←
          try
            let result ← extractFile contents sourceName
            pure (some result)
          catch e =>
            if isJson then
              IO.eprintln (diagnosticsToJson #[{
                severity := .error
                message := s!"Lean elaboration failed: {e}"
                file := some sourceName
              }])
            else
              IO.eprintln s!"error: Lean elaboration failed: {e}"
            pure none
        let some result := result?
          | return 2
        if !isJson then
          for message in result.messages do
            IO.eprint message
            if !message.endsWith "\n" then
              IO.eprintln ""
        if !result.errors.isEmpty then
          if isJson then
            IO.eprintln (diagnosticsToJson result.diagnostics)
          else
            for message in result.errors do
              IO.eprint message
              if !message.endsWith "\n" then
                IO.eprintln ""
            IO.eprintln "error: Lean reported errors; no LaTeX was written."
          return 2
        if opts.check then
          if isJson then
            IO.eprintln (diagnosticsToJson result.diagnostics)
          return 0
        let doc := buildDocument sourceName result.items opts.cfg result.env?
        let allDiagnostics := result.diagnostics ++ doc.diagnostics
        if !isJson then
          printWarnings doc.warnings
        if !doc.errors.isEmpty then
          if isJson then
            IO.eprintln (diagnosticsToJson allDiagnostics)
          else
            for message in doc.errors do
              IO.eprintln s!"error: {message}"
            IO.eprintln "error: rendering aborted because --fallback=error was selected."
          return 3
        if opts.stdout || (fromStdin && opts.output.isNone) then
          if isJson then
            IO.eprintln (diagnosticsToJson allDiagnostics)
          IO.print doc.latex
          return 0
        else
          let outputPath := opts.output.getD (defaultOutput inputPath)
          let wrote ←
            try
              IO.FS.writeFile (System.FilePath.mk outputPath) doc.latex
              pure true
            catch e =>
              if isJson then
                IO.eprintln (diagnosticsToJson (allDiagnostics.push {
                  severity := .error
                  message := s!"cannot write '{outputPath}': {e}"
                  file := some outputPath
                }))
              else
                IO.eprintln s!"error: cannot write '{outputPath}': {e}"
              pure false
          if !wrote then
            return 4
          if isJson then
            IO.eprintln (diagnosticsToJson allDiagnostics)
          else
            IO.eprintln s!"Wrote {outputPath}"
          return 0

end Cli

end LeaVenTex
