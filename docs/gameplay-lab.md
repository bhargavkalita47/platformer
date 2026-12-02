# Gameplay lab 01 — movement

Temporary geometry and UI for testing, not final level design or art.

Controls: A/D or arrows, Space/W/Up jump, R reset, Tab hide tuning.
Eight adjustable movement parameters: speed, acceleration, braking, jump strength, gravity, fall multiplier, coyote time and jump buffer.
Short/long jumps use jump release. Falling into a gap resets the player to spawn.
Three gap widths and ascending platforms provide repeatable traversal experiments. Defaults are provisional; judge them in play.
No combat, abilities, narrative, health or progression implemented yet. Keep the original pipeline check scene available for diagnostics.

## Iteration 02 — snappy controller

Provisional values: speed 365, acceleration 10000, braking 14000, jump speed 540, gravity 1900, fall multiplier 1.55. Reversal acceleration is 1.8 times ground acceleration; normal air control is 82 percent of ground control, with full reversal assistance. S/Down fast-falls while descending. Camera smoothing is faster. Existing tuning sliders remain available. No dash, double jump, or wall jump yet; test ordinary movement first.
