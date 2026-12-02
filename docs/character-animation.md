# Character animation v1

All 79 individual PNGs in 16 repository-root animation folders are loaded by scenes/characters/character_visual.gd. Player art is rendered with nearest filtering, one idle-derived scale (36 px nominal standing height), stable per-clip median anchors and mirrored facing. Frame sizes and alpha bounds are read from actual imported textures at runtime. No physics, collision shape, camera, combat data, input or level changes.

- Idle and run loop; run FPS follows speed. Jump, fall, land, wall hug/slide and wall kick follow actual controller state. Dash frames follow charge/travel progress. Dodge and guard poses follow actual dodge. Hurt animation follows hitstun; death afterimage and recover pose do not delay checkpoint reset.
- Light/heavy attack chains are shared visual sequences for all respective directional moves; frames 0–2 anticipate, 3–5 strike, 6–7 recover, synchronized to frame data and hitstop. This is a provisional mapping, not a claim that the source frames were individually authored for every move. Guard pose is visual only, not a block mechanic. Crouch/slide use compressed guard/dodge poses because no dedicated sprites were uploaded. Enemies remain placeholders; these are protagonist assets.
- GitHub's binary fetch is unavailable, so visual orientation, silhouette bounds, canvas padding and the actual animation order must be checked in a browser. Assumes source faces right. The browser regression checks all frames load and light/heavy attack animation selection, alongside the existing mouse tests. It does not judge art quality or alignment.

## Sprite scale pass

Increase nominal standing sprite height from 36 to 54 world pixels (1.5×), retaining the same scale across clips and feet anchor at the existing collision floor. Death afterimage follows the same scale. Collision and combat hurtboxes remain 20×36 (standing); the upper visual silhouette extends outside the hurtbox. This is a provisional presentation adjustment, not a physics rebalance.
