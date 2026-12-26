# Production Acceptance Report — 2026-12-26
**Project:** LEGENDS OF THE FRACTURED WORLD  
**Branch:** main  
**Purpose:** Record what was actually approved, automated and verified, and what still requires a playable build or human-created assets.

## Executive status
| Requested item | Status | Evidence |
|---|---|---|
| 1. Route and progression approval | **Approved as baseline** | The user instructed the project to proceed after reviewing the canonical route and progression. This authorizes the route below as the implementation baseline; playtest findings may still require changes. |
| 2. Exhaustive reward simulation | **Automated DP audit added** | `tools/economy_exhaustive.py` checks all reward source rows, totals, exact reachable totals for every 10-quest selection and every 10-secret selection, and the combined independent bounds. CI runs it. |
| 3. Real gameplay and balance tests | **Not honestly certifiable yet** | Headless CI can validate scripts/scenes and smoke tests, but cannot assess human game feel, difficulty, readability, comfort or accessibility. A human playtest protocol is specified below. |
| 4. Final art, animation, music and VFX | **Not produced** | Existing project art is placeholder geometry. Final assets require a production pass, import, integration and in-engine review; written art/audio briefs are not finished assets. |
| 5. Build and integrate all 15 regions | **2 of 15 have playable vertical slices; 13 remain** | Ashen Kingdom and Emerald Forest have connected scenes, traversal gates, NPC/objective spawners and boss encounters. The manifest is still a plan for the other regions, not completed levels. |

## 1. Approved route baseline
The canonical first-discovery route is approved as the working baseline:

Reino das Cinzas → Floresta Esmeralda → Abismo Submerso → Deserto dos Ossos → Cidade Celestial → Montanhas Congeladas → Vulcão Eterno → Pântano dos Condenados → Reino dos Cogumelos → Catedral Esquecida → Jardim das Almas → Império Mecânico → Oceano Perdido → Dimensão Fragmentada → Trono dos Antigos.

The 9 optional/late cross-links are recorded in `game/data/region_manifest.json`. This approval does not freeze the design against evidence from later playtests.

## 2. Exhaustive reward simulation
The reward audit uses dynamic programming over resource totals. It merges source selections that produce the same (MA, FM, E) vector, so it calculates exact reachable totals without attempting to iterate billions of source combinations individually.

- 50 side quests; choosing any 10 gives **10,272,278,170** source combinations.
- 30 secret areas; choosing any 10 gives **30,045,015** source combinations.
- Combined quest + secret source selections: **308,630,751,701,822,500**.
- Distinct reachable totals for 10 selected quests: **13,450**.
- Distinct reachable totals for 10 selected secrets: **1,292**.
- Exact independent bounds including all 15 mandatory regional bosses:
  - **MA: 30–63**
  - **FM: 30–58**
  - **E: 0–273**
- Main-route income remains 30 MA + 30 FM. After the four health upgrades (20 FM) and one full weapon tune path (16 MA + 6 FM), the route leaves **14 MA + 4 FM**.

The DP method is exact for the reachable resource vectors and extrema. It is not a brute-force listing of each individual source subset; all subsets with identical totals are represented by one state. The audit asserts row counts and source totals so ledger edits fail CI if totals drift. GitHub Actions run 164 passed both Python audits, Godot headless import, main-scene startup, boss/NPC/quest smoke tests, region progression tests and the Emerald Forest content smoke test.

## 3. Human playtest protocol — required before balance sign-off
Automated tests are not substitutes for the following. Record each session, build commit, controller, resolution, player health and observed failures.

### Cohort and configurations
- At least 5 independent testers for the first vertical slice, including at least 2 who have not seen the design.
- Test 6, 8 and 10 maximum-health configurations.
- Test keyboard and a supported controller once controller input is implemented.
- Test first-time players separately from returning players.

### Required scenarios
1. First 10 minutes: movement, jump buffer, coyote time, dash, first enemy and first checkpoint.
2. Ashen Warden: record attempt count, fight duration, hits received, time spent telegraphing, attacks that appear unavoidable and whether recovery windows are readable.
3. Quest/NPC: interact, accept, leave/re-enter, progress, complete, reload save, verify no duplicate reward.
4. Route comprehension: ask the tester to identify the next main route and one optional route without coaching.
5. Accessibility: text readability, contrast, motion comfort, input remapping once implemented, and whether hazards can be read before impact.

### Acceptance thresholds (initial targets, revise with evidence)
- No mandatory progression softlock in any tested save.
- No duplicate unique reward after reload or re-entry.
- At least 4/5 first-time testers identify the main route without verbal help.
- At least 4/5 testers can explain the boss's major telegraph/counterplay after two attempts.
- No mandatory jump depends on frame-perfect input.
- Every reported unavoidable hit, lost save or blocked progression is a release blocker until reproduced and fixed.

Do not tune only for the average. Keep the intended difficulty, but make failure legible and recovery fair.

## 4. Final asset production gates
The current visual prototype uses simple polygon placeholders. Final art is not complete until every asset is integrated and reviewed in motion.

### Per-region asset package
- One parallax background set (far, mid, near), with looping variants where needed.
- One tileset with solid, one-way, hazard and breakable tile rules.
- Landmark set, foreground silhouettes and environmental storytelling props.
- Player animation set: idle, run, jump, fall, land, dash, attack, hurt, heal, interact and defeat.
- At least 3 distinct regular enemy families per region with readable silhouettes and telegraphs.
- Major boss sprite/rig, bespoke animation states, hit effects, phase transition and defeat sequence.
- NPC portraits or in-world animation, dialogue UI states and interaction feedback.
- Region VFX and a sound palette that do not obscure hazards.

### Audio package
- One exploration theme and one tension/combat layer per region, designed for seamless transitions.
- Unique boss theme or adaptive boss layer for each major encounter.
- Player movement/combat/heal/interaction sounds, enemy telegraphs and hit feedback.
- Ambient loops and distinct audio landmarks.
- Mix pass for music, SFX and dialogue; provide volume controls and reduced-flash/visual alternatives for important cues.

### Integration and rights
All art, animation, music and SFX must be original or properly licensed, have source files retained, be named consistently and pass Godot import checks. No final asset should be approved from a still image alone; check it in motion at native game scale.

## 5. Fifteen-region implementation gates
The manifest contains the 15 region identities, 140 room briefs, 15 regional boss IDs, 14 main-route links and 9 optional/late links. The graph validator checks all regions, room counts, boss IDs, critical-path edges and graph connectivity. The Ashen Kingdom and Emerald Forest are now connected playable slices: bidirectional gates, scene transitions, player resource carry-over, saved region/spawn state, Ashen enemies/NPCs/boss, and Forest Thornlings, Iven/Aru/Vell, quest-objective spawns, checkpoint shrine and Thornmother Vire. Defeating Thornmother unlocks Gancho de Esporos. The forest scene is not yet a complete ten-room region and its exit toward the Abismo Submerso is still sealed.

A region is only "implemented" when it has:
1. Actual room scenes with collision and measured platform geometry.
2. A safe hub/checkpoint, map bounds and tested camera limits.
3. Main-route and optional connections with working gates.
4. NPCs and objective placements connected to real world interactions.
5. Regular enemy placements and encounter pacing.
6. Its regional boss arena, checkpoint return and one-time reward.
7. Secrets, pickups and readable environmental clues.
8. Save/reload coverage and no sequence-break softlocks.
9. Art/audio integration and in-engine playtest sign-off.

A room name in the manifest or a boss scene resource does not meet this definition.

## 6. CI scope and release rule
CI should run:
- Reward DP audit.
- Region manifest graph audit.
- Godot headless import and script validation.
- Main-scene startup.
- Boss/NPC/quest smoke tests.

GitHub Actions run 164 (commit `a41fcd554e772b3d0e06ed9eb5847ed5b9e4e2a0`) passed the reward audit, world graph audit, Godot import, main-scene startup, boss/NPC/quest tests, region progression test and Emerald Forest content smoke test. A green CI run means the automated checks passed. It does **not** certify final balance, final art, final audio, all 15 playable regions or release readiness.

## Final decision
The route baseline, automated reward simulation and world graph validator are completed. Two connected region slices are playable in the project; 13 regions, human playtesting, final asset production and release validation remain production work. A green CI run is not a human playtest or release certification.
