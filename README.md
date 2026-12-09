# UltraVisuals

**Version 0.4.0** — Dark Purple Aesthetic visual effects and cosmetic companions for Roblox experiences that install both the server and client components.

This is a **Roblox Studio project**, not a Solara/executor injector. Shared cosmetics and player tags only work in experiences where the developer installs the server script.

## Included in 0.4.0

- Dark Purple GUI with Dashboard, Visuals, Camera, Cosmetics, Optimizer, Favorites and Settings.
- Responsive scaling, draggable window, RightShift toggle and floating reopen button.
- Per-feature toggles, keybinds, Toggle/Hold modes, intensity sliders and favorites.
- Profile Save/Load/Reset per Roblox UserId using DataStore.
- Visuals: Motion Blur, Bloom, Fullbright, Night Mode, Crosshair, FPS Counter, Depth of Field, Sun Rays and Color Correction.
- Camera: local FOV Controller and Cinematic Bars.
- Cosmetics: Purple Aura, Purple Pet, Angel Wings, Rainbow Trail, Cat Companion, Ghost Companion, Halo, Floating Crown, Dog Companion, Butterfly Wings and Floating Orbs.
- Settings: Network Presence and Hide Other Tags (local-only).
- OWNER title checked server-side against username `nnnnjsxcnkjwdc`; displayed name is `Pizza_loveer`.

## Install in Roblox Studio

1. Open your own experience in Roblox Studio.
2. Put `src/server/UltraVisuals.server.lua` into a normal **Script** under `ServerScriptService`.
3. Put `src/client/UltraVisuals.client.lua` into a **LocalScript** under `StarterPlayer > StarterPlayerScripts`.
4. Publish the experience. To test profiles in Studio, enable **Game Settings > Security > Enable Studio Access to API Services**.
5. Use **Test > Start** with two players to test replicated cosmetics and player tags.

The repository includes `default.project.json` for Rojo.

## Important limitations

- A local script cannot make cosmetics visible to every player in arbitrary third-party Roblox games. The server component must be installed by the experience owner.
- Cosmetics are built from simple Roblox parts and do not use marketplace assets.
- Optimizer currently provides performance monitoring rather than claiming to force hidden graphics settings or guarantee FPS gains.
- Camera and post-processing controls affect only the local player.
- Owner status is checked server-side by Roblox username, not by a client-provided display string.
- This is an incremental foundation, not the full 260-item roadmap.

## Files

- `src/server/UltraVisuals.server.lua` — owner verification, shared tags/cosmetics and profile DataStore.
- `src/client/UltraVisuals.client.lua` — Dark Purple UI, local effects, camera controls, keybinds and profiles.
- `default.project.json` — Rojo project mapping.
