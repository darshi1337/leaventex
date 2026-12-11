import Lake
open Lake DSL

package «leaventex» where
  version := v!"0.1.0"

@[default_target]
lean_lib «LeaVenTex» where

@[default_target]
lean_exe «leaventex» where
  root := `Main
  supportInterpreter := true

lean_exe «render-tests» where
  root := `Tests
  supportInterpreter := true
