# Platformer

Godot 4.7 project. The initial scene is Chapter I: Dusk Ruins, an authored traversal level. Press L to switch between the game and the original movement laboratory.

## Cloud workflow

- GitHub Actions imports the Godot project, starts it headlessly, exports a single-threaded Web build, and uploads the output as an artifact.
- Pull requests build without publishing. Main builds deploy to GitHub Pages after validation.
- One-time setup: Settings > Pages > Build and deployment > Source > GitHub Actions. Then run the Godot cloud build workflow.
- Intended public playtest address: https://bhargavkalita47.github.io/platformer/ (available only after successful deployment).
- The build pins Godot 4.7.2 and caches the official Linux binary and web export templates. Browser export requires WebGL 2.
- GitHub Pages was selected to avoid Cloudflare Pages' 25 MiB per-file limit on the Godot WASM binary. Revisit hosting if game assets outgrow Pages limits.
- Local development: git pull, open project.godot in Godot 4.7.x, F5. Commit and push changes normally.
- Builds and editor caches are excluded from Git. Do not commit tokens or export credentials.
