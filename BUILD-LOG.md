=== lean Pythagoras.lean ===
'pythagoras' depends on axioms: [propext, Classical.choice, Quot.sound]
exit: 0

=== lake build ===
ℹ [2/3] Replayed Pythagoras
info: Pythagoras.lean:68:0: 'pythagoras' depends on axioms: [propext, Classical.choice, Quot.sound]
Build completed successfully (3 jobs).
exit: 0

=== grep for sorry / axiom / admit ===
68:#print axioms pythagoras

=== versions ===
Lean (version 4.24.0, x86_64-unknown-linux-gnu, commit 797c613eb9b6d4ec95db23e3e00af9ac6657f24b, Release)
Lake version 5.0.0-src+797c613 (Lean version 4.24.0)

=== Mathlib attempt (abandoned, 2026-12-09) ===
A Mathlib version over Real was attempted first: `lake update` with
`require mathlib from git ... @ v4.24.0` was started, but after about
7 minutes the clone had reached only 82 MB of roughly 1 GB, and the
machine had under 1 GB of RAM available, so downloading the prebuilt
Mathlib cache (about 2 GB) and importing it would very likely have run
out of memory. The attempt was stopped. The proof delivered here is
therefore the core-Lean rational version above, which compiles on this
machine with no downloads. A Mathlib Real version would use the
identical argument with `ring` in place of the explicit rewrite chains.
