# Machine-readable diagnostics

By default, `leaventex` emits Lean messages and renderer warnings/errors as
human-readable text on standard error. Pass `--diagnostics json` (or
`--diagnostics=json`) to emit them as structured JSON on standard error instead.

When `--diagnostics json` is active:

- Standard error receives **only** the JSON document (no `Wrote <file>` or
  plain-text summary lines), even when there are zero diagnostics.
- Standard output is unchanged (for example when `--stdout` or `-` is used).
- Exit codes are unchanged (`0` on success, `1` on usage error, `2` on Lean
  parse/elaboration error, `3` on rendering error, `4` on I/O error).

## Schema (version 1)

The JSON payload is an object with two fields:

```json
{
  "version": 1,
  "diagnostics": [
    {
      "severity": "warning",
      "message": "unsupported constant 'LeaVenTexExamples.double'",
      "file": "examples/Basic.lean",
      "range": {
        "start": { "line": 39, "column": 0 },
        "end": { "line": 39, "column": 44 }
      }
    }
  ]
}
```

### Top-level fields

| Field | Type | Description |
| --- | --- | --- |
| `version` | `integer` | Schema version, currently `1`. |
| `diagnostics` | `array` | Ordered list of diagnostic objects (empty array `[]` when none). |

### Diagnostic object fields

| Field | Type | Description |
| --- | --- | --- |
| `severity` | `string` | `"warning"` or `"error"`. |
| `message` | `string` | Human-readable diagnostic message. |
| `file` | `string \| null` | Source file path (or `"(stdin)"` for `-`), or `null` if no file applies. |
| `range` | `object \| null` | Source span `{ "start": Position, "end": Position }`, or `null` if unavailable (e.g. I/O or usage errors). |

### Position object fields

Positions use Lean's `Position` convention:

| Field | Type | Description |
| --- | --- | --- |
| `line` | `integer` | 1-based line number. |
| `column` | `integer` | 0-based column offset. |

The range `[start, end)` is half-open. When a Lean compiler message has no end
position, `end` equals `start`. For renderer warnings and `--fallback=error`
failures, `range` spans the declaration being rendered.
