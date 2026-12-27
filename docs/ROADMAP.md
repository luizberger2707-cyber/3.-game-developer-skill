# Roadmap — LEGENDS OF THE FRACTURED WORLD

Legend: [x] implemented in repository; [ ] not implemented or still requires in-engine/playtest validation.

## Technical foundation
- [x] Godot 4 project, main scene and input map.
- [x] Player controller with acceleration, air control, variable jump, coyote time and jump buffer.
- [x] Camera follow and HUD.
- [x] GitHub Actions headless import and startup validation.
- [ ] Run a human playtest in the Godot editor and tune movement/collision feel.

## Kingdom of Ash — first playable chapter
- [x] Veyr melee combat, hit window, cooldown, health, knockback and invulnerability.
- [x] Dash ability and healing charges.
- [x] Ashen Crawler ground enemy.
- [x] Cinder Wisp flying enemy.
- [x] Elder NPC dialogue.
- [x] Memory Shard collectible and quest progression.
- [x] Shrine checkpoint and health restoration.
- [x] Ashen Warden boss with telegraphed wind-up and charge attack.
- [x] Local save of quest flags, boss state, checkpoint and player position.
- [ ] Tune boss attack timings, hitboxes, enemy damage and ability cooldowns through playtesting.
- [ ] Replace placeholder geometry with final art, animation and VFX.

## Pre-production design package
- [x] Define all 15 regions, their identities, landmarks, conflicts, traversal themes and world links.
- [x] Specify 25 important NPCs and their state model.
- [x] Design 80 regular enemy variants and 40 boss encounters.
- [x] Define 22 traversal abilities, 10 weapon styles, 50 side quests, 30 secrets and four endings.
- [x] Document accessibility, save-state and progression safety requirements.
- [x] Create room graphs and level-design briefs for all 15 regions.
- [x] Specify boss phases, enemy AI archetypes and initial balance targets.
- [x] Draft key NPC dialogue states and five cinematic beat sheets.
- [x] Define visual direction, animation requirements, regional audio and asset pipeline.
- [x] Establish the full design package as the implementation baseline; the user authorized development on 2026-12-26.

## Metroidvania expansion
- [ ] Build the remaining 13 major regions and their connected room graphs; Ashen and Emerald Forest now have playable scenes.
- [x] Add persistent room-discovery tracking to the world progression service, validating room names against the canonical region manifest.
- [x] Add an in-game world-map overlay with region visitation, room counts, route/gate status and global exploration percentage.
- [x] Pause gameplay while the map is open; allow closing with M or Escape and ensure scene exit cannot leave the game paused.
- [x] Centralize total/discovered room counts and world exploration percentage in the progression service, with smoke-test coverage.
- [ ] Discover every individual room through room-volume triggers and render per-room fog-of-war; current region entry records only the first manifest room.
- [x] Extend the world progression smoke test to cover first discovery, duplicate discovery, unknown rooms and unknown regions.
- [ ] Complete the full ability-gated progression network and prevent softlocks; bidirectional travel and the first two region gates are implemented.
- [ ] Add the planned weapon set and expanded combat moves.
- [ ] Create the remaining boss roster and distinct enemy families.
- [ ] Build NPC arcs, side quests, secret areas, collectibles and endings.
- [ ] Add additional save slots, settings and accessibility options.
- [ ] Create original music, sound design, animation and final visual effects.

## Quality and release
- [ ] Manual playtesting across keyboard/controller and different resolutions.
- [ ] Balance, performance, save corruption and progression regression tests.
- [ ] Add controller remapping, accessibility settings and localization.
- [ ] Export and test Windows builds.

## Completion standard
A file committed to GitHub is not automatically verified. Automated validation confirms project import and scene startup only. Gameplay claims require in-engine playtesting.


## User's current production instruction
**Implementation hold lifted:** on 2026-12-26 the user explicitly authorized continuing implementation. Continue in small, tested vertical slices; do not mistake planned content for finished gameplay.


## Design-only work completed in this pass
- [x] Region room graphs and level-design blueprint.
- [x] Encounter AI archetypes, balance targets and boss mechanic briefs.
- [x] Key NPC dialogue trees and cinematic beat sheets.
- [x] Art, animation, VFX, audio and asset-pipeline bible.

**Implementation is authorized.** Continue from the first playable chapter, prioritizing connected traversal and progression. Documents remain plans, not finished assets or tested gameplay.


## Final review and specialist roster
- [x] Perform static consistency review of design documents and current prototype scripts.
- [x] Publish canonical world route and ability acquisition/gate matrix.
- [x] Record prototype risks and pre-production acceptance gates.
- [x] Create 16 reusable specialist agent profiles and collaboration protocol.
- [x] User approved proceeding with the canonical route as the implementation baseline.
- [x] Complete written boss sheets for all 40 encounters, state-based dialogue for all 25 NPCs, and first-pass numeric economy specification.\n- [x] Run critical-path economy arithmetic simulation; critical-path affordability passes. See docs/ECONOMY_AND_PROTOTYPE_TEST_REPORT.md.\n- [x] Publish exact one-time reward IDs and fixed reward values for all 50 quests, 30 secrets, 25 optional bosses and 15 regional anchors; document critical-path and completionist totals in `docs/EXACT_REWARD_LEDGER_AND_ECONOMY_SCENARIOS.md`.\n- [ ] Validate boss/economy values through in-engine playtests.
- [ ] User approves the canonical route, ability-gate matrix and completed design bible.\n- [x] User authorized vertical-slice implementation.

The 16 agent profiles are role instructions, not autonomous agents running in the background. The completed written design bible is docs/COMPLETE_BOSS_NPC_BALANCE_BIBLE.md. All 40 boss sheets, 25 NPC state/dialogue entries and a first-pass economy model are now documented. The reward ledger has passed the exhaustive dynamic-programming audit and the first implementation slices are underway; human playtests and final balance validation remain pending. Subsequent implementation passes have added region progression, gates, transitions and the playable Emerald Forest; final art and the remaining regions are still pending.
\n\n## Test report\n- [Economy & Prototype Test Report](ECONOMY_AND_PROTOTYPE_TEST_REPORT.md): critical-path economy arithmetic passes; the exact reward ledger is now documented; exhaustive combination enumeration, in-engine economy validation and boss playtesting remain pending.\n

## Implementation pass — 2026-12-26
- [x] Ashen Warden now transitions into a second phase at half health, with a delayed phase-two tell, faster charge, and safe recovery window.
- [x] Boss visual tint is restored after attacks and phase transition.
- [x] Player defeat now has a brief defeat state before checkpoint respawn instead of instant teleportation.
- [x] Memory Shard's one-time heal-charge reward is granted on pickup only; quest turn-in no longer attempts a duplicate reward.
- [x] Added a runtime dialogue catalog with four states for all 25 named NPCs.
- [x] Added a reusable StoryNPC component and connected Elder Orun to the shared catalog.
- [x] Added a headless smoke test for all 100 dialogue entries and the implemented Ashen Warden's phase transition/defeat.
- [ ] Connect the remaining NPC quest flags, authored objective logic, branching choices and cinematic outcomes to world events.
- [ ] Implement and playtest the other 39 boss encounters. Ashen Warden and Thornmother Vire are connected to playable region scenes; the remaining boss scenes still need individual arena integration and playtesting.
- [ ] Run human playtests for hitboxes, timing, damage, difficulty at 6/8/10 health, and controls. CI smoke tests are not a substitute.


## Boss and NPC runtime implementation — 2026-12-26
- [x] Added a data-driven roster for all 40 bosses with stable IDs, regions, health, movement speed, pattern family, phase count and reward.
- [x] Added 40 individual boss scene resources, each configured to its roster ID.
- [x] Added a shared runtime boss controller with telegraph, active attack, recovery, phase transitions, health signals and defeat rewards.
- [x] Added distinct attack-range profiles for charge, dive, burrow, roots, pulse/resonance, tide/shards, slam/vent/bounce, projectile, gears, mirror/echo, linked/stance and trial/regent pattern families.
- [x] Added a boss encounter spawner that loads a boss by ID.
- [x] Added 25 individual NPC scene resources and a reusable story NPC component.
- [x] Added six dialogue states per NPC, display names, persistent quest identifiers and choice storage.
- [x] Added 25 objective definitions with persistent start/progress/completion tracking and one-time completion flags.
- [x] Added reusable collectible quest-objective pickups and a regional objective spawner; the Ashen prototype wires Orun, Nima and Sera quests.
- [x] Added region-based NPC spawning; the Ashen prototype scene now spawns its regional cast.
- [x] Expanded the headless smoke test to instantiate every boss and NPC scene and exercise quest progression.
- [x] Godot CI run 137 passed on commit `05b1c42f43b3514bedfa0b5b89f9fdf73968c978`; see `docs/BOSS_NPC_RUNTIME_TEST_REPORT.md`.
- [ ] Boss scenes currently share a controller and placeholder polygon art. Their roster stats and pattern families differ, but each boss still needs bespoke animation, arena hazards, full attack sequences, VFX/audio and individual playtesting.
- [ ] NPCs have individual scenes, six dialogue lines, persistent quest state and objective APIs; their authored objectives still need to be connected to actual world collectibles, switches, boss outcomes and cinematic branches in each region.
- [ ] No human playtest or balance certification has been performed for the 40 encounters.


## Production pass — route, economy and world graph — 2026-12-26
- [x] User authorized proceeding with the canonical route and progression as the implementation baseline; changes remain possible after playtesting.
- [x] Add structured 15-region manifest with all 140 room briefs, 15 regional boss IDs, 14 main-route edges and 9 shortcut/late links: `game/data/region_manifest.json`.
- [x] Add exact DP reward audit covering every possible selection of 10 quests and every possible selection of 10 secrets; equal reward totals are merged without losing exact reachable totals.
- [x] Verify 50 quest rows, 30 secret rows, 25 optional boss rows and exact currency totals.
- [x] Calculate 10-quest / 10-secret source-set counts and exact independent reward bounds.
- [x] Add structural world graph validator: `tools/validate_world_manifest.py`.
- [x] Add both validators to GitHub Actions.
- [x] CI run 142: reward DP audit PASS; 15-region graph audit PASS; Godot import, main-scene startup and boss/NPC/quest smoke tests PASS. See Actions run `52019742235`.
- [ ] Create and integrate actual playable room scenes, measured collision geometry, gates, NPC/objective placements, enemies, secrets, boss arenas and save coverage for all 15 regions.
- [ ] Complete human playtests and balance sign-off using `docs/PRODUCTION_ACCEPTANCE_REPORT.md`.
- [ ] Produce and integrate final original art, animation, music, VFX and SFX; current art remains placeholder geometry.


## World progression foundation — 2026-12-26
- [x] Add a Godot autoload service that reads the canonical region manifest at runtime.
- [x] Track current region, visited regions and unlocked traversal abilities.
- [x] Validate travel against explicit directed links and ability gates; reject unknown regions and non-adjacent travel.
- [x] Persist world progression in a dedicated ConfigFile at user://region_progress.cfg.
- [x] Add a headless smoke test and CI step for region lookup, ability gates, adjacency and visit tracking.
- [x] Connect the progression service to in-world gates and actual scene transitions between the first two regions.
- [x] Build the Floresta Esmeralda as a playable region and connect it bidirectionally to the Ashen chapter.
- [ ] Expand save migration and sequence-break/softlock tests; human playtests are still required.

The progression service is a technical foundation only; it does not yet create region scenes, draw the world map, or make the 15-region route playable.


## Playable vertical slice 2 — Ashen Kingdom ↔ Emerald Forest — 2026-12-26
- [x] Add a reusable in-world region gate with proximity prompt, manifest-based route checks and safe scene existence validation.
- [x] Add bidirectional traversal for connected region links; ability requirements are enforced in both directions.
- [x] Preserve player health and healing charges when changing regions.
- [x] Persist the current region, visited regions, unlocked abilities and pending spawn/checkpoint position.
- [x] Resume the last saved region when launching the main scene (Ashen or Emerald Forest).
- [x] Create the Emerald Forest as a playable Godot scene with distinct forest palette, canopy layers, platforms and collision geometry.
- [x] Connect three forest NPCs (Iven, Aru and Vell), their regional quest-objective spawners, two Thornling enemies and the Thornmother Vire boss encounter.
- [x] Connect the Forest Shrine to checkpoint restoration and persistent save state.
- [x] Defeating Thornmother Vire unlocks Gancho de Esporos in the progression service.
- [x] Add automated smoke coverage for the forest scene, return gate, NPC population, quest spawner and boss instance.
- [x] GitHub Actions run 164 passed, including economy, world graph, Godot import, main-scene startup, boss/NPC tests, progression tests and Emerald Forest content test.
- [ ] Conduct human playtests for the gate prompt, scene transition feel, forest platforming, enemy placement, NPC interaction and boss balance.
- [ ] Build the Abismo Submerso as the third playable region; its route unlock is already represented in the manifest and the forest boss grants the required Gancho de Esporos.
- [ ] Replace current polygon placeholder art with final original art, animation, VFX and audio.

The Emerald Forest is a playable vertical slice, not a finished 10-room region. Its current scene is a connected combat/exploration slice with a return gate, regional NPCs, objective pickups, checkpoint and boss. The other 13 regions still require implementation.


## Playable vertical slice 3 — Abismo, Deserto e Cidade Celestial — 2026-12-26
- [x] Add a reusable adventure-region controller for regional HUD, NPC interaction, shrine checkpoints, boss events and ability rewards.
- [x] Build a playable Abismo Submerso scene with distinct underwater palette, platforms, Abyssal Skitter enemy variants, Mira and Dagan, quest-objective spawner, shrine and O Sino Afogado.
- [x] Connect Floresta Esmeralda ↔ Abismo Submerso using the Gancho de Esporos gate.
- [x] Connect Abismo Submerso ↔ Deserto dos Ossos using Pulso de Maré; O Sino Afogado unlocks that ability.
- [x] Build a playable Deserto dos Ossos scene with bone-dune palette, platforms, Bone Scuttler enemy variants, Kesh, quest-objective spawner, shrine and Colosso Ossuário.
- [x] Connect Deserto dos Ossos ↔ Cidade Celestial using Véu de Areia; Colosso Ossuário unlocks that ability.
- [x] Build a playable Cidade Celestial scene with suspended-city palette, platforms, Sky Sentinel enemy variants, Oruun the Glassmaker and Elyra, quest-objective spawner, shrine and Serafim do Elevador Partido.
- [x] Connect Cidade Celestial ↔ Montanhas Congeladas using Asa de Retorno; the Seraph boss unlocks that ability.
- [x] Add automated smoke coverage for the three scenes, their gates, checkpoints, NPC populations, objectives and regional bosses.
- [ ] Complete the remaining 11 regions, add the full authored room graphs, and conduct in-engine playtests.
- [ ] Replace placeholder polygon art and shared enemy behavior with final art, animations, bespoke AI, audio and effects.

These three scenes are playable vertical slices, not complete multi-room regional maps. Their regional NPC and quest content is spawned from the existing catalogs; bespoke quest event integration and human playtesting remain pending.


## Playable vertical slices 3–5 — 2026-12-26
- [x] Add connected Abismo Submerso, Deserto dos Ossos and Cidade Celestial scenes, each with two enemy instances, regional NPC/objective spawners, shrine, bidirectional route gates and boss encounter.
- [x] Add three reusable enemy scene variants for the new environments.
- [x] Add connected Montanhas Congeladas, Vulcão Eterno and Pântano dos Condenados vertical slices, each with regional palette, traversal platforms, enemies, NPC/objective spawners, checkpoint, route gates and boss encounter.
- [x] Add Frost Ram, Slag Walker and Bog Maskling scene variants.
- [x] Extend the headless region expansion test to validate the six newly implemented regions and their main-route links.
- [ ] Complete multi-room layouts, unique enemy AI, bespoke boss mechanics/arenas, secret rooms, and human playtesting for these slices.
- [ ] Replace polygon placeholders with final original art, animation, VFX and audio.

The six expansion scenes are connected vertical slices, not finished full-size regions. Their enemy variants currently share the existing patrol/contact behavior, and the bosses use the shared boss controller; bespoke implementation and playtesting remain outstanding.


## Playable vertical slices 6–8 — 2026-12-26
- [x] Add connected Reino dos Cogumelos, Catedral Esquecida and Jardim das Almas scenes with distinct regional palettes, traversal platforms, enemy instances, regional NPC/objective spawners, checkpoints, route gates and boss encounters.
- [x] Add Capling, Vellum Wisp and Petal Echo enemy scene variants.
- [x] Extend the automated expansion smoke test to cover nine connected region slices and their main-route gates through the Império Mecânico entrance.
- [ ] Build multi-room layouts, unique enemy AI, bespoke boss arenas/mechanics, secrets and human-tested platforming for these slices.
- [ ] Replace polygon placeholders with final original art, animation, VFX and audio.

The new scenes are vertical slices, not finished full-size regions. Enemy variants currently share the existing patrol/contact behavior, and bosses use the shared encounter controller; bespoke implementation and playtesting remain outstanding.


## Playable vertical slices 9–11 — 2026-12-26
- [x] Add connected Império Mecânico, Oceano Perdido and Dimensão Fragmentada scenes, each with distinct palettes, platforms, enemy variants, NPC/objective spawners, checkpoints, route gates and boss encounters.
- [x] Add Polarity Drone, Brine Stalker and Phase Shade enemy scene variants.
- [x] Connect Maera's NPC placement to the Fractured Dimension story region.
- [x] Extend the headless region smoke test to cover twelve connected region slices and their main-route gates through the Trono dos Antigos entrance.
- [ ] Complete multi-room layouts, unique enemy AI, bespoke boss arenas/mechanics, secrets, and human-tested traversal for these slices.
- [ ] Replace polygon placeholders with final original art, animation, VFX and audio.

The three new regions are connected vertical slices, not finished full-size regions. Their enemy variants still share the existing patrol/contact behavior, and bosses use the shared encounter controller; bespoke implementation and playtesting remain outstanding.


## Final region vertical slice — 2026-12-26
- [x] Add Trono dos Antigos as the final connected region, gated by Síntese from the Dimensão Fragmentada.
- [x] Add the final throne arena layout, checkpoint, return gate, regional NPC/objective spawners, two Anchor Guard enemies and the Regente Vazio boss encounter.
- [x] Extend the headless region smoke test to include all thirteen expansion regions and the final boss region.
- [ ] Complete the throne's multi-room endgame route, ending choices, final cinematics, bespoke boss mechanics and human playtesting.
- [ ] Replace all remaining placeholder geometry with final original art, animation, VFX and audio.

All 15 canonical regions now have a scene file in the repository (Ashen Kingdom and Emerald Forest plus thirteen expansion scenes). This is scene coverage, not a claim that all 15 are complete, polished or human-playtested full regions. The expansion scenes remain compact vertical slices.


## Localization, platform controls, menu themes, credits and music — 2026-12-26
- [x] Add a language selector for ten major languages: Portuguese, English, Mandarin Chinese, Hindi, Spanish, French, Arabic, Bengali, Russian and Urdu.
- [x] Localize the main menu, settings, credits, core HUD labels and core action names; apply right-to-left layout to Arabic and Urdu screens.
- [x] Add a settings screen with saved language, master/music/effects volume, fullscreen, and five menu background palettes inspired by the idea of selectable title-screen looks (all art remains original).
- [x] Add keyboard and mouse defaults plus common gamepad defaults; allow players to rebind keyboard keys, mouse buttons, controller buttons and controller axes. Persist custom bindings in user settings.
- [x] Add pause menu access to settings and return-to-title actions.
- [x] Add a scrolling credits scene and connect the final region's boss defeat to the credits sequence.
- [x] Add a procedural original ambient music prototype with per-region root notes, modes and tempo profiles; music volume is independently adjustable.
- [x] Add a headless smoke test for language keys, input actions and menu/settings/credits scene resources.
- [ ] Complete professional translation of all NPC dialogue, quest text, item descriptions, boss names, story/cinematics, tutorials and every remaining in-world string in all ten languages. Current localization is a first-pass interface/HUD foundation, not a complete game translation.
- [ ] Add native QA for Chinese, Hindi, Bengali, Arabic and Urdu fonts, line wrapping, glyph coverage and RTL interaction order.
- [ ] Replace the procedural music prototype with fully composed, recorded/mixed original regional themes, boss themes, transitions, ambience and sound effects. The current synth is a functional placeholder and not a final soundtrack.
- [ ] Test real keyboards, mouse configurations, Xbox/PlayStation/generic controllers, hot-plugging, analog deadzones and rebinding conflicts on supported platforms.
- [ ] Finalize end-credit contributor names, localization and the chosen ending text; verify all four ending paths before release.

### Implementation notes
- Settings are saved in `user://settings.cfg`; the existing game save remains separate.
- The title-screen background selector changes palette presets, not a copyrighted Hollow Knight background or copied artwork.
- Default gamepad layout uses left stick for movement, A/Cross for jump, X/Square for attack, Y/Triangle for interact, B/Circle for dash, right shoulder for heal and Start for pause. All can be rebound.
- MusicDirector currently synthesizes an original layered ambient motif at runtime. It establishes region-specific musical identity and a replaceable playback system, but does not substitute for final studio-quality compositions.



## Functional world map — 2026-12-27
- [x] Add an in-game map overlay toggled with M in the Ashen chapter and all AdventureRegion scenes.
- [x] Display all fifteen canonical regions, current region, visited regions, and per-region discovered-room counts.
- [x] Display aggregate discovered-room progress and percentage across the canonical manifest.
- [x] Automatically record the first authored room when entering each implemented region scene.
- [x] Add progression smoke assertions for room totals and discovery percentage.
- [ ] Add room-boundary discovery triggers for every authored room; current scenes record their entry room only.
- [ ] Validate map layout and input behavior in a running Godot client; CI/runtime verification is pending.


## World map integration follow-up — 2026-12-27
- [x] Ensure the shared world map overlay is also created in the Emerald Forest scene controller (RegionWorld).
- [x] Consume the M key consistently whether opening or closing the map.
- [x] List canonical main routes and shortcuts in the map, showing whether their ability requirements are currently satisfied.
- [ ] Build spatially accurate room boundaries and reveal triggers after the level layouts are authored; the current two playable regions are still continuous prototype spaces.

- [x] Extend progression smoke coverage to reload a second service instance and verify region, visited-room, discovery, and ability persistence round-trip.


## World-map interaction and exploration metrics — 2026-12-27
- [x] World-map overlay now pauses gameplay and can be dismissed with M or Escape.
- [x] Overlay cleanup always releases the pause state when its scene is removed.
- [x] Progression service exposes total room count, discovered room count and global discovery percentage for consistent UI use.
- [x] Smoke test covers world-wide exploration metrics in addition to save/load and room validation.
- [ ] The map still needs a spatial room layout, per-room discovery triggers, and visual fog-of-war. The current overlay is a functional region/route summary, not the finished navigable cartographic map.
- [ ] Latest commits have not yet produced a GitHub Actions run in the connector response; automated validation is unconfirmed.


## Per-room discovery implementation — 2026-12-27
- [x] Add reusable Area2D discovery volumes that record a canonical room when Veyr enters.
- [x] Place ten individual discovery volumes across the Kingdom of Ash playable scene.
- [x] Place ten individual discovery volumes across the Emerald Forest playable scene.
- [x] Extend the map overlay to show discovered room names and conceal undiscovered room names for visited regions.
- [x] Add smoke checks that the room-discovery and map scripts can be loaded.
- [ ] Add spatially accurate room coordinates and visual connections; current volumes partition the two existing playable regions into broad traversal sections.
- [ ] Build discovery volumes and playable room scenes for the other thirteen regions.
- [ ] Validate scene import and collision behavior in Godot CI and perform in-engine playtests.


## Room-discovery integration and CI coverage — 2026-12-27
- [x] Attach the map overlay to the Ashen opening world scene as well as the Emerald Forest region scene.
- [x] Add a repository-side validator that compares every discovery trigger in both playable scenes against the canonical room manifest.
- [x] Add the room-discovery validator to the Godot GitHub Actions workflow before engine import.
- [ ] Confirm the new workflow run and inspect its logs; the GitHub connector did not return a run for the latest push at the time of this update.
- [ ] Validate Area2D entry behavior, map pause/resume, and room boundaries in a real Godot runtime.
- [ ] Add equivalent room geometry and discovery triggers as additional regions become playable.


## Complete canonical room discovery coverage — 2026-12-27
- [x] Add one manifest-backed discovery volume for every room in the thirteen expanded region scenes.
- [x] Extend the repository validator to all 15 regions, including the Ashen opening world and Emerald Forest.
- [x] Check each region scene exists and that its discovery trigger names match the canonical room list exactly.
- [x] Fix the validator's scene-node parsing so it splits actual Godot `[node ...]` blocks.
- [ ] Await GitHub Actions run #326 and inspect the Godot import/headless results.
- [ ] Playtest trigger overlap, boundaries, and map discovery in the Godot editor/runtime; static manifest checks do not prove in-game collision behavior.


## World-map lifecycle correction — 2026-12-27
- [x] Remove a duplicate map-overlay instantiation in the Ashen world controller; the duplicate could create two CanvasLayers responding to the same map input and pause state.
- [ ] Verify the single-overlay behavior in the Godot runtime and confirm the latest CI run completes.


## Unmade Veyr — coordinated clone feint

The `cooldown_feint` move creates two short-lived spectral clones on opposite sides of the player. Their attacks are staggered, then each clone dashes across the player's initial position with a brief active collision window. Clone count is capped and the positioning/destination helpers are covered by the boss smoke test. This is a prototype combat behavior; final animation, audio, and in-game playtesting remain pending.
