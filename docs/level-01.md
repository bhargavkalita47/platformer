# Chapter I — Dusk Ruins

First playable traversal chapter (working title). Uses the uploaded architecture, foliage_water, props, set_pieces and parallax_background assets. The movement lab is still accessible with L; L returns to the chapter. All physics tuning is unchanged, including camera intensity 0.5. Added a per-scene fall limit and respawn signal to the shared controller.

## Design intent

- Teach → practice → combine → release: safe movement and low pit; larger jumps and slide; a wider breach with recovery platform; alternate wall kicks with optional outside ascent; elevated rhythm and a major crossing; descending terraces and shrine.
- About 8,040 world pixels, 750 px of traversable vertical span including high optional platform. The main route is left to right, with optional three echoes; no required collection gate.
- Four automatic rest points. Falls and R reset to last rest point; echoes persist during the run. Final shrine shows completion, elapsed time and counts, Enter restarts.
- 110 px wall shaft; body width 20 px. Wide safe landing; stepping route beside the shaft. Gaps increase gradually, with lower catch ledges on the first larger challenges. No combat, health cost, branching choices, or permanent story decisions yet; those systems do not exist. Environmental lines are provisional.
- Background landmarks are non-solid; painted masonry exactly overlays explicit collision rectangles. Trim transparent padding at load, preserve aspect on props, keep terrain rim aligned to collider. Imported art is not visually inspected here because the GitHub connection only serves text; first art pass needs browser inspection.

## Playtest checklist

1. Start: jump across the small raised step and walk out of the low catch pit; R returns to start.
2. Jump aqueduct gap; slide under 25 px clearance, stand at exit and activate checkpoint 1.
3. Cross 320 px breach using air jump/dash or low ledge; enter shaft from beneath the left wall. Alternate kicks; try outside steps if needed. Activate high court checkpoint.
4. Cross the high ruins; collect optional upper echo; activate broken bridge checkpoint.
5. Cross 390 px gap or use the lower islands, descend terraces, activate shrine approach checkpoint and reach temple door.
6. Verify fall reset, persistent echoes, completion panel, Enter replay, L lab and L return. Check visual seams, texture cropping, sprite scale, collision alignment and camera framing.

CI's existing headless import/startup smoke test validates level startup; startup code checks checkpoint support and missing marker/decor assets. It is not an automated full route traversal. No claim of human playtesting.
