# UltraVisuals

**Version 1.0.0** — Dark Purple Aesthetic visual effects and cosmetic companions for Roblox experiences that install both the server and client components.

This is a **Roblox Studio project**, not a Solara/executor injector. Shared cosmetics and player tags only work in experiences where the developer installs the server script.

## Included in 1.0.0

- Four new replicated cosmetics: Phoenix Wings, Moon Halo, Orbiting Stars and Sparkle Aura.
- Three new Dashboard presets: Phoenix, Moonlight and Starfall.
- Custom replicated avatar skin palettes in Cosmetics: Default, Violet, Shadow, Ice, Rose, Emerald and Golden.
- Skin choice is included in profile Save/Load and restores the original avatar colors when Default is selected.
- New replicated cosmetics: Crystal Wings, Star Halo, Comet Trail and Heart Orbit.
- New local visuals: Avatar Glow and Violet Atmosphere, including Avatar Glow restoration after respawn.
- Three new Dashboard presets: Starry Night, Crystal Core and Celestial.
- Dedicated phone/tablet layout with full-screen responsive panel and compact horizontal navigation.
- Touch-sized page controls, mobile search placement, and automatic layout switching when rotating or resizing the screen.
- Desktop layout remains unchanged on wider screens.

- Interface customization: choose 75%, 85%, 95%, 100% or 110% UI scale, with automatic viewport fitting.
- Center Window button restores the dashboard to the middle of the screen.

- Dark Purple GUI with Dashboard, Visuals, Camera, Cosmetics, Optimizer, Favorites and Settings.
- Responsive scaling, draggable window, RightShift toggle, floating reopen button and touch-friendly controls.
- Four Dashboard presets: Violet Dream, Angelic, Cinematic and Night Violet. Presets replace active Visuals, Camera and Cosmetics effects.
- Cosmetic network updates are batched to avoid dropping rapid consecutive changes.
- Per-feature toggles, keybinds, Toggle/Hold modes, intensity sliders and favorites.
- Profile Save/Load/Reset per Roblox UserId using DataStore.
- Visuals: Motion Blur, Bloom, Fullbright, Night Mode, Crosshair, FPS Counter, Depth of Field, Sun Rays and Color Correction.
- Camera: local FOV Controller and Cinematic Bars.
- Cosmetics: custom body-color skins plus Purple Aura, Purple Pet, Angel Wings, Rainbow Trail, Cat Companion, Ghost Companion, Halo, Floating Crown, Dog Companion, Butterfly Wings, Floating Orbs, Crystal Wings, Star Halo, Comet Trail, Heart Orbit, Phoenix Wings, Moon Halo, Orbiting Stars and Sparkle Aura.
- Settings: Network Presence and Hide Other Tags (local-only).
- OWNER title checked server-side against username `nnnnjsxcnkjwdc`; displayed name is `Pizza_loveer`.

## Install in Roblox Studio

1. Open Roblox Studio and create/open your own Baseplate experience.
2. In Explorer, open `ServerScriptService`. Click **+** → **Script**. Paste all of `src/server/UltraVisuals.server.lua` into it.
3. In Explorer, open `StarterPlayer` → `StarterPlayerScripts`. Click **+** → **LocalScript**. Paste all of `src/client/UltraVisuals.client.lua` into it.
4. Press **Play**. The menu should appear automatically. Press **Right Shift** to hide/show it.
5. If the menu is visible but shared cosmetics do not work, check that the server Script is inside `ServerScriptService`.
6. Publish the experience and enable **Game Settings > Security > Enable Studio Access to API Services** only if you want to test profile saving.
7. Use **Test > Start** with two players to test replicated cosmetics and player tags.

The repository includes `default.project.json` for Rojo.

## Final 1.0.0 release notes

- The final release expands the replicated cosmetics catalog and adds three themed presets.
- All new cosmetic requests are validated on the server and use intensity values clamped between 0 and 1.
- Existing profiles, saved skin palettes, mobile layout, keybinds and interface scale remain supported.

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
