# UltraVisuals

**Version 0.3.0** — Dark Purple Aesthetic visual effects and cosmetic companions for Roblox experiences that install both the server and client components.

This is a **Roblox Studio project**, not a Solara/executor injector. Shared cosmetics and player tags only work in experiences where the developer installs the server script.

## Included in 0.3.0

- Dark Purple GUI with Dashboard, Visuals, Cosmetics, Optimizer, Favorites and Settings.
- Responsive UI scaling for smaller screens.
- Draggable title area, RightShift show/hide and a floating UV button to reopen the panel.
- Search, per-feature toggles, keybinds, Toggle/Hold modes, intensity sliders and favorites.
- Keybind conflict prevention; Backspace clears a key while assigning a bind.
- Profile Save/Load/Reset and favorites stored per Roblox UserId using DataStore.
- Local effects: Motion Blur, Bloom, Fullbright, Night Mode, Crosshair and FPS Counter.
- Network cosmetics: Purple Aura, Purple Pet, Angel Wings, Rainbow Trail, Cat Companion, Ghost Companion, Halo and Floating Crown.
- OWNER title is checked on the server against username `nnnnjsxcnkjwdc`; title display name is `Pizza_loveer`.

## Install in Roblox Studio

1. Open your own experience in Roblox Studio.
2. Put `src/server/UltraVisuals.server.lua` into a normal **Script** under `ServerScriptService`.
3. Put `src/client/UltraVisuals.client.lua` into a **LocalScript** under `StarterPlayer > StarterPlayerScripts`.
4. Publish the experience. To test DataStore profiles in Studio, enable **Game Settings > Security > Enable Studio Access to API Services**.
5. Use **Test > Start** with two players to test the replicated player labels and cosmetics.

The repository includes `default.project.json` for Rojo.

## Important limitations

- A local script cannot make cosmetics visible to every player in arbitrary third-party Roblox games. The server component must be installed by the experience owner.
- Cosmetics are made from simple built-in Roblox parts; custom meshes and marketplace assets are not included.
- Optimizer currently provides monitoring rather than claiming to force hidden graphics settings or guarantee FPS gains.
- Owner status is checked server-side by Roblox username, not by a client-provided display string.
- This is an incremental foundation; it does not yet implement the complete 260-item feature roadmap.

## Files

- `src/server/UltraVisuals.server.lua` — owner verification, shared tags/cosmetics and profile DataStore.
- `src/client/UltraVisuals.client.lua` — Dark Purple interface, local visual effects, controls and profile UI.
- `default.project.json` — Rojo project mapping.
