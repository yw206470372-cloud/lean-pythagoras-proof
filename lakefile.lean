import Lake
open Lake DSL

package pythagoras where
  version := v!"0.1.0"

@[default_target]
lean_lib Pythagoras where
  roots := #[`Pythagoras]
